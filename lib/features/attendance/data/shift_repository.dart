import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/shift_validator.dart';
import '../domain/shift_with_breaks.dart';

class ShiftValidationException implements Exception {
  const ShiftValidationException(this.errors);

  final List<ShiftValidationError> errors;

  @override
  String toString() => 'ShiftValidationException($errors)';
}

/// Reads shifts with their breaks and applies admin edits.
/// Every admin change is validated, needs a reason and is written to the
/// edit log in the same transaction.
class ShiftRepository {
  ShiftRepository(this._db, {this._clock = const Clock()});

  final AppDatabase _db;
  final Clock _clock;

  /// Shifts that started in [fromUtc, toUtc), oldest first.
  Future<List<ShiftWithBreaks>> shiftsInRange(
    DateTime fromUtc,
    DateTime toUtc, {
    int? workerId,
  }) => _rangeQuery(fromUtc, toUtc, workerId).get().then(_group);

  Stream<List<ShiftWithBreaks>> watchShiftsInRange(
    DateTime fromUtc,
    DateTime toUtc, {
    int? workerId,
  }) => _rangeQuery(fromUtc, toUtc, workerId).watch().map(_group);

  Stream<List<ShiftWithBreaks>> watchOpenShifts() =>
      _joined((s) => s.clockOut.isNull()).watch().map(_group);

  Future<List<ShiftWithBreaks>> openShiftsForWorker(int workerId) =>
      _joined((s) => s.workerId.equals(workerId) & s.clockOut.isNull())
          .get()
          .then(_group);

  Future<ShiftWithBreaks?> byId(int id) async {
    final list = await _joined((s) => s.id.equals(id)).get().then(_group);
    return list.isEmpty ? null : list.single;
  }

  Future<ShiftWithBreaks?> latestForWorker(int workerId) async {
    final latest =
        await (_db.select(_db.shifts)
              ..where((s) => s.workerId.equals(workerId) & s.voidedAt.isNull())
              ..orderBy([(s) => OrderingTerm.desc(s.clockIn)])
              ..limit(1))
            .getSingleOrNull();
    return latest == null ? null : byId(latest.id);
  }

  Future<void> updateShift(
    int id,
    ShiftDraft draft, {
    required String reason,
  }) => _db.transaction(() async {
    final before = await byId(id);
    if (before == null) throw StateError('Shift $id not found');
    await _validate(before.shift.workerId, draft, exceptShiftId: id);

    await (_db.update(_db.shifts)..where((s) => s.id.equals(id))).write(
      ShiftsCompanion(
        clockIn: Value(draft.clockIn),
        clockOut: Value(draft.clockOut),
        note: Value(draft.note),
        isManuallyEdited: const Value(true),
      ),
    );
    await _replaceBreaks(id, draft.breaks);
    await _log(
      id,
      'updated',
      reason,
      oldValues: _snapshotOf(before),
      newValues: _snapshot(draft),
    );
  });

  Future<int> addManualShift(
    int workerId,
    ShiftDraft draft, {
    required String reason,
  }) => _db.transaction(() async {
    await _validate(workerId, draft);
    final id = await _db
        .into(_db.shifts)
        .insert(
          ShiftsCompanion.insert(
            workerId: workerId,
            clockIn: draft.clockIn,
            clockOut: Value(draft.clockOut),
            note: Value(draft.note),
            isManuallyEdited: const Value(true),
          ),
        );
    await _replaceBreaks(id, draft.breaks);
    await _log(id, 'created', reason, newValues: _snapshot(draft));
    return id;
  });

  /// Admin confirms a long break / long shift without break is correct.
  Future<void> acknowledge(int id, {required String reason}) =>
      _db.transaction(() async {
        final now = _clock.nowUtc();
        await (_db.update(_db.shifts)..where((s) => s.id.equals(id))).write(
          ShiftsCompanion(
            attentionAcknowledgedAt: Value(now),
            isManuallyEdited: const Value(true),
          ),
        );
        await _log(
          id,
          'acknowledged',
          reason,
          newValues: {'acknowledgedAt': now.toIso8601String()},
        );
      });

  /// Soft delete for an accidental shift; it disappears from every list.
  Future<void> voidShift(int id, {required String reason}) =>
      _db.transaction(() async {
        final before = await byId(id);
        if (before == null) throw StateError('Shift $id not found');
        final now = _clock.nowUtc();
        await (_db.update(_db.shifts)..where((s) => s.id.equals(id))).write(
          ShiftsCompanion(voidedAt: Value(now)),
        );
        await _log(
          id,
          'voided',
          reason,
          oldValues: _snapshotOf(before),
          newValues: {'voidedAt': now.toIso8601String()},
        );
      });

  Future<List<ShiftEditLog>> editLog(int shiftId) =>
      (_db.select(_db.shiftEditLogs)
            ..where((l) => l.shiftId.equals(shiftId))
            ..orderBy([(l) => OrderingTerm.asc(l.editedAt)]))
          .get();

  // --- helpers -------------------------------------------------------------

  JoinedSelectStatement<HasResultSet, dynamic> _rangeQuery(
    DateTime fromUtc,
    DateTime toUtc,
    int? workerId,
  ) => _joined((s) {
    var where =
        s.clockIn.isBiggerOrEqualValue(fromUtc) &
        s.clockIn.isSmallerThanValue(toUtc);
    if (workerId != null) where = where & s.workerId.equals(workerId);
    return where;
  });

  JoinedSelectStatement<HasResultSet, dynamic> _joined(
    Expression<bool> Function($ShiftsTable s) filter,
  ) {
    final s = _db.shifts;
    final b = _db.breakEntries;
    return _db.select(s).join([leftOuterJoin(b, b.shiftId.equalsExp(s.id))])
      ..where(filter(s) & s.voidedAt.isNull())
      ..orderBy([OrderingTerm.asc(s.clockIn), OrderingTerm.asc(b.breakStart)]);
  }

  List<ShiftWithBreaks> _group(List<TypedResult> rows) {
    final shifts = <int, Shift>{};
    final breaks = <int, List<BreakEntry>>{};
    for (final row in rows) {
      final shift = row.readTable(_db.shifts);
      shifts[shift.id] = shift;
      final list = breaks.putIfAbsent(shift.id, () => []);
      final br = row.readTableOrNull(_db.breakEntries);
      if (br != null) list.add(br);
    }
    return [
      for (final shift in shifts.values)
        ShiftWithBreaks(shift, breaks[shift.id]!),
    ];
  }

  Future<void> _validate(
    int workerId,
    ShiftDraft draft, {
    int? exceptShiftId,
  }) async {
    final query = _db.select(_db.shifts)
      ..where((s) => s.workerId.equals(workerId) & s.voidedAt.isNull());
    if (exceptShiftId != null) {
      query.where((s) => s.id.equals(exceptShiftId).not());
    }
    final others = [
      for (final s in await query.get()) (start: s.clockIn, end: s.clockOut),
    ];
    final errors = ShiftValidator.validate(
      draft,
      now: _clock.nowUtc(),
      otherShifts: others,
    );
    if (errors.isNotEmpty) throw ShiftValidationException(errors);
  }

  Future<void> _replaceBreaks(int shiftId, List<TimeRange> breaks) async {
    await (_db.delete(
      _db.breakEntries,
    )..where((b) => b.shiftId.equals(shiftId))).go();
    for (final b in breaks) {
      await _db
          .into(_db.breakEntries)
          .insert(
            BreakEntriesCompanion.insert(
              shiftId: shiftId,
              breakStart: b.start,
              breakEnd: Value(b.end),
            ),
          );
    }
  }

  Future<void> _log(
    int shiftId,
    String action,
    String reason, {
    Map<String, Object?>? oldValues,
    required Map<String, Object?> newValues,
  }) async {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) throw ArgumentError('A reason is required');
    await _db
        .into(_db.shiftEditLogs)
        .insert(
          ShiftEditLogsCompanion.insert(
            shiftId: shiftId,
            action: action,
            oldValues: Value(oldValues == null ? null : jsonEncode(oldValues)),
            newValues: jsonEncode(newValues),
            reason: trimmed,
            editedAt: _clock.nowUtc(),
          ),
        );
  }

  static Map<String, Object?> _snapshotOf(ShiftWithBreaks s) => _snapshot(
    ShiftDraft(
      clockIn: s.shift.clockIn,
      clockOut: s.shift.clockOut,
      breaks: s.breakRanges,
      note: s.shift.note,
    ),
  );

  static Map<String, Object?> _snapshot(ShiftDraft d) => {
    'clockIn': _iso(d.clockIn),
    'clockOut': _iso(d.clockOut),
    'breaks': [
      for (final b in d.breaks) {'start': _iso(b.start), 'end': _iso(b.end)},
    ],
    'note': d.note,
  };

  static String? _iso(DateTime? t) => t?.toUtc().toIso8601String();
}

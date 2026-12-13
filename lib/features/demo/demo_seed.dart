import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/time/amsterdam.dart';

/// Fixed demo workers so testers know the codes.
const demoWorkers = [
  ('Sari', '1234'),
  ('Budi', '2345'),
  ('Dewi', '3456'),
  ('Rizal', '4567'),
  ('Anna', '5678'),
];

/// Fills the database with ~5 weeks of realistic shifts, including a few
/// that need attention (forgotten clock-out, long break, no break).
/// Workers whose code already exists are skipped, so running it twice is safe.
class DemoSeed {
  DemoSeed(this._db, {DateTime? nowUtc, Random? random})
    : _now = (nowUtc ?? DateTime.now()).toUtc(),
      _random = random ?? Random(42);

  final AppDatabase _db;
  final DateTime _now;
  final Random _random;

  Future<({int workers, int shifts})> run() => _db.transaction(() async {
    var workers = 0;
    var shifts = 0;
    final today = Amsterdam.dayOf(_now);

    for (final (index, (name, code)) in demoWorkers.indexed) {
      final exists = await (_db.select(
        _db.workers,
      )..where((w) => w.code.equals(code))).getSingleOrNull();
      if (exists != null) continue;
      final workerId = await _db
          .into(_db.workers)
          .insert(
            WorkersCompanion.insert(
              name: name,
              code: code,
              hourlyRateCents: Value(1350 + index * 50),
              createdAt: _now.subtract(const Duration(days: 60)),
            ),
          );
      workers++;

      for (var back = 35; back >= 1; back--) {
        final day = DateTime(today.year, today.month, today.day - back);
        if (_random.nextInt(7) < 2) continue; // day off
        final late = _random.nextBool();
        final startHour = late ? 16 : 10;
        final start = Amsterdam.fromLocal(
          day.year,
          day.month,
          day.day,
          startHour,
          _random.nextInt(4) * 5,
        );
        final length = Duration(minutes: 300 + _random.nextInt(240));
        final breakStart = start.add(
          Duration(minutes: 150 + _random.nextInt(60)),
        );
        final breakLength = Duration(minutes: 20 + _random.nextInt(25));
        await _shift(workerId, start, start.add(length), [
          (breakStart, breakStart.add(breakLength)),
        ]);
        shifts++;
      }
    }
    if (workers == 0) return (workers: 0, shifts: 0);

    // Cases for the Needs Attention list (stage 4).
    final ids = await _db.select(_db.workers).get();
    int idOf(String code) => ids.firstWhere((w) => w.code == code).id;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final twoDays = DateTime(today.year, today.month, today.day - 2);
    DateTime at(DateTime d, int h, [int m = 0]) =>
        Amsterdam.fromLocal(d.year, d.month, d.day, h, m);

    // Rizal forgot to clock out yesterday (can still clock in today).
    shifts -= await _deleteOn(idOf('4567'), yesterday);
    await _shift(idOf('4567'), at(yesterday, 16), null, []);
    // Dewi: break of 2.5 hours two days ago.
    shifts -= await _deleteOn(idOf('3456'), twoDays);
    await _shift(idOf('3456'), at(twoDays, 10), at(twoDays, 19), [
      (at(twoDays, 13), at(twoDays, 15, 30)),
    ]);
    // Anna: 7 hours without any break yesterday (soft warning).
    shifts -= await _deleteOn(idOf('5678'), yesterday);
    await _shift(idOf('5678'), at(yesterday, 11), at(yesterday, 18), []);
    return (workers: workers, shifts: shifts + 3);
  });

  Future<void> _shift(
    int workerId,
    DateTime clockIn,
    DateTime? clockOut,
    List<(DateTime, DateTime)> breaks,
  ) async {
    final id = await _db
        .into(_db.shifts)
        .insert(
          ShiftsCompanion.insert(
            workerId: workerId,
            clockIn: clockIn,
            clockOut: Value(clockOut),
          ),
        );
    for (final (start, end) in breaks) {
      await _db
          .into(_db.breakEntries)
          .insert(
            BreakEntriesCompanion.insert(
              shiftId: id,
              breakStart: start,
              breakEnd: Value(end),
            ),
          );
    }
  }

  Future<int> _deleteOn(int workerId, DateTime day) async {
    final from = Amsterdam.fromLocal(day.year, day.month, day.day);
    final to = Amsterdam.fromLocal(day.year, day.month, day.day + 1);
    final shifts =
        await (_db.select(_db.shifts)..where(
              (s) =>
                  s.workerId.equals(workerId) &
                  s.clockIn.isBiggerOrEqualValue(from) &
                  s.clockIn.isSmallerThanValue(to),
            ))
            .get();
    for (final s in shifts) {
      await (_db.delete(_db.shifts)..where((x) => x.id.equals(s.id))).go();
    }
    return shifts.length;
  }
}

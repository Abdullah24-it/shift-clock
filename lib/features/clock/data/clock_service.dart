import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../../attendance/data/shift_repository.dart';
import '../../attendance/domain/attention_rules.dart';
import '../../attendance/domain/shift_with_breaks.dart';
import '../../settings/data/settings_repository.dart';

enum WorkerClockState { notClockedIn, working, onBreak }

enum ClockAction { clockIn, startBreak, endBreak, clockOut }

extension WorkerClockStateActions on WorkerClockState {
  /// The buttons the clock screen shows for this state. On break, End Break
  /// is the main button; Clock Out (which also ends the break) is secondary.
  List<ClockAction> get allowedActions => switch (this) {
    WorkerClockState.notClockedIn => const [ClockAction.clockIn],
    WorkerClockState.working => const [
      ClockAction.startBreak,
      ClockAction.clockOut,
    ],
    WorkerClockState.onBreak => const [
      ClockAction.endBreak,
      ClockAction.clockOut,
    ],
  };
}

sealed class ClockResult {
  const ClockResult();
}

class ClockRecorded extends ClockResult {
  const ClockRecorded(this.action, this.atUtc);

  final ClockAction action;
  final DateTime atUtc;
}

/// A second event for the same worker within [ClockService.duplicateWindow].
class ClockIgnoredDuplicate extends ClockResult {
  const ClockIgnoredDuplicate();
}

/// The action does not fit the worker's current state (e.g. stale screen).
class ClockNotAllowed extends ClockResult {
  const ClockNotAllowed(this.state);

  final WorkerClockState state;
}

/// Worker-facing clock in/out logic. Returns no totals on purpose.
class ClockService {
  ClockService(
    this._db,
    this._shifts,
    this._settings, {
    this._clock = const Clock(),
  });

  static const duplicateWindow = Duration(seconds: 30);

  final AppDatabase _db;
  final ShiftRepository _shifts;
  final SettingsRepository _settings;
  final Clock _clock;

  Future<WorkerClockState> stateOf(int workerId) async {
    final current = await _currentShift(workerId);
    if (current == null) return WorkerClockState.notClockedIn;
    return current.isOnBreak
        ? WorkerClockState.onBreak
        : WorkerClockState.working;
  }

  Future<ClockResult> perform(int workerId, ClockAction action) =>
      _db.transaction(() async {
        final now = _clock.nowUtc();

        final latest = await _shifts.latestForWorker(workerId);
        if (latest != null &&
            now.difference(latest.lastEventAt) < duplicateWindow) {
          return const ClockIgnoredDuplicate();
        }

        final current = await _currentShift(workerId);
        final state = current == null
            ? WorkerClockState.notClockedIn
            : current.isOnBreak
            ? WorkerClockState.onBreak
            : WorkerClockState.working;
        if (!state.allowedActions.contains(action)) {
          return ClockNotAllowed(state);
        }

        switch (action) {
          case ClockAction.clockIn:
            await _db
                .into(_db.shifts)
                .insert(
                  ShiftsCompanion.insert(workerId: workerId, clockIn: now),
                );
          case ClockAction.startBreak:
            await _db
                .into(_db.breakEntries)
                .insert(
                  BreakEntriesCompanion.insert(
                    shiftId: current!.id,
                    breakStart: now,
                  ),
                );
          case ClockAction.endBreak:
            await _endOpenBreak(current!, now);
          case ClockAction.clockOut:
            // Clocking out during a break ends the break at the same time.
            await _endOpenBreak(current!, now);
            await (_db.update(_db.shifts)
                  ..where((s) => s.id.equals(current.id)))
                .write(ShiftsCompanion(clockOut: Value(now)));
        }
        return ClockRecorded(action, now);
      });

  /// The open shift the worker is on now. Shifts left open from an earlier
  /// day (or open too long) are ignored here so the worker can clock in
  /// again; they stay flagged on the admin dashboard.
  Future<ShiftWithBreaks?> _currentShift(int workerId) async {
    final limits = (await _settings.load()).limits;
    final now = _clock.nowUtc();
    final open = await _shifts.openShiftsForWorker(workerId);
    for (final s in open.reversed) {
      final stale = AttentionRules.evaluate(s, now: now, limits: limits).any(
        (i) =>
            i.type == AttentionType.missingClockOut ||
            i.type == AttentionType.shiftOpenTooLong,
      );
      if (!stale) return s;
    }
    return null;
  }

  Future<void> _endOpenBreak(ShiftWithBreaks shift, DateTime now) async {
    final open = shift.openBreak;
    if (open == null) return;
    await (_db.update(_db.breakEntries)..where((b) => b.id.equals(open.id)))
        .write(BreakEntriesCompanion(breakEnd: Value(now)));
  }
}

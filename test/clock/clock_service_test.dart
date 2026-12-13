import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/core/time/clock.dart';
import 'package:toko_frederik_clock/features/attendance/data/shift_repository.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_calculator.dart';
import 'package:toko_frederik_clock/features/clock/data/clock_service.dart';
import 'package:toko_frederik_clock/features/settings/data/settings_repository.dart';
import 'package:toko_frederik_clock/features/workers/data/worker_repository.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  late AppDatabase db;
  late FixedClock clock;
  late ShiftRepository shifts;
  late ClockService service;
  late int workerId;

  setUp(() async {
    db = memoryDatabase();
    clock = FixedClock(ams(2026, 3, 10, 9));
    shifts = ShiftRepository(db, clock: clock);
    service = ClockService(db, shifts, SettingsRepository(db), clock: clock);
    workerId = await WorkerRepository(
      db,
      clock: clock,
    ).add(name: 'Sari', code: '4821');
  });

  tearDown(() => db.close());

  Future<ClockResult> act(ClockAction a, {Duration after = Duration.zero}) {
    clock.advance(after);
    return service.perform(workerId, a);
  }

  test('full day: in, break, back, out', () async {
    expect(await service.stateOf(workerId), WorkerClockState.notClockedIn);
    expect(await act(ClockAction.clockIn), isA<ClockRecorded>());
    expect(await service.stateOf(workerId), WorkerClockState.working);

    await act(ClockAction.startBreak, after: const Duration(hours: 3));
    expect(await service.stateOf(workerId), WorkerClockState.onBreak);

    await act(ClockAction.endBreak, after: const Duration(minutes: 30));
    await act(
      ClockAction.clockOut,
      after: const Duration(hours: 4, minutes: 30),
    );
    expect(await service.stateOf(workerId), WorkerClockState.notClockedIn);

    final s = (await shifts.latestForWorker(workerId))!;
    final t = ShiftCalculator.forShift(s)!;
    expect(t.total, const Duration(hours: 8));
    expect(t.paid, const Duration(hours: 7, minutes: 30));
  });

  test('clocking out while on break ends the break at that time', () async {
    await act(ClockAction.clockIn);
    await act(ClockAction.startBreak, after: const Duration(hours: 4));
    expect(
      await act(ClockAction.clockOut, after: const Duration(minutes: 15)),
      isA<ClockRecorded>(),
    );

    final s = (await shifts.latestForWorker(workerId))!;
    expect(s.isOpen, isFalse);
    expect(s.openBreak, isNull);
    expect(s.breaks.single.breakEnd, s.shift.clockOut);
    expect(ShiftCalculator.forShift(s)!.paid, const Duration(hours: 4));
  });

  test('repeated taps within 30 seconds are ignored', () async {
    await act(ClockAction.clockIn);
    expect(
      await act(ClockAction.clockOut, after: const Duration(seconds: 10)),
      isA<ClockIgnoredDuplicate>(),
    );
    expect(
      await act(ClockAction.clockOut, after: const Duration(seconds: 25)),
      isA<ClockRecorded>(),
    );
  });

  test('action that does not fit the state is refused', () async {
    expect(await act(ClockAction.endBreak), isA<ClockNotAllowed>());
    expect(await act(ClockAction.clockOut), isA<ClockNotAllowed>());
    await act(ClockAction.clockIn);
    expect(
      await act(ClockAction.clockIn, after: const Duration(minutes: 5)),
      isA<ClockNotAllowed>(),
    );
  });

  test('forgot to clock out yesterday: can clock in today, old shift stays '
      'open for the admin', () async {
    clock.now = ams(2026, 3, 10, 17);
    await act(ClockAction.clockIn);

    clock.now = ams(2026, 3, 11, 9);
    expect(await service.stateOf(workerId), WorkerClockState.notClockedIn);
    expect(await act(ClockAction.clockIn), isA<ClockRecorded>());

    final open = await shifts.openShiftsForWorker(workerId);
    expect(open, hasLength(2));
    expect(await service.stateOf(workerId), WorkerClockState.working);
  });

  test('late shift across midnight can still clock out normally', () async {
    clock.now = ams(2026, 3, 10, 18);
    await act(ClockAction.clockIn);
    clock.now = ams(2026, 3, 11, 1, 30);
    expect(await service.stateOf(workerId), WorkerClockState.working);
    expect(await act(ClockAction.clockOut), isA<ClockRecorded>());
    final s = (await shifts.latestForWorker(workerId))!;
    expect(s.businessDay, DateTime(2026, 3, 10));
  });
}

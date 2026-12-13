import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/providers.dart';
import 'package:toko_frederik_clock/core/security/attempt_guard.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/core/time/clock.dart';
import 'package:toko_frederik_clock/features/clock/data/clock_service.dart';
import 'package:toko_frederik_clock/features/clock/presentation/clock_controller.dart';
import 'package:toko_frederik_clock/features/demo/demo_seed.dart';
import 'package:toko_frederik_clock/features/workers/data/worker_repository.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  group('AttemptGuard', () {
    test('locks after 5 failures for 30 seconds', () {
      final clock = FixedClock(ams(2026, 3, 10, 9));
      final guard = AttemptGuard(clock: clock);
      for (var i = 0; i < 4; i++) {
        guard.recordFailure();
      }
      expect(guard.isLocked, isFalse);
      guard.recordFailure();
      expect(guard.remainingLock(), const Duration(seconds: 30));
      clock.advance(const Duration(seconds: 30));
      expect(guard.isLocked, isFalse);
    });

    test('success resets the count', () {
      final guard = AttemptGuard(clock: FixedClock(ams(2026, 3, 10, 9)));
      for (var i = 0; i < 4; i++) {
        guard.recordFailure();
      }
      guard.recordSuccess();
      guard.recordFailure();
      expect(guard.isLocked, isFalse);
    });
  });

  group('ClockController', () {
    late AppDatabase db;
    late FixedClock clock;
    late ProviderContainer container;

    setUp(() async {
      db = memoryDatabase();
      clock = FixedClock(ams(2026, 3, 10, 9));
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
        ],
      );
      await WorkerRepository(db, clock: clock).add(name: 'Sari', code: '4821');
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    ClockController controller() =>
        container.read(clockControllerProvider.notifier);
    ClockUiState state() => container.read(clockControllerProvider);

    Future<void> enter(String code) async {
      for (final d in code.split('')) {
        controller().addDigit(d);
      }
      await controller().submit();
    }

    test('valid code shows actions, clock in shows confirmation', () async {
      await enter('4821');
      final actions = state() as WorkerActions;
      expect(actions.worker.name, 'Sari');
      expect(actions.status, WorkerClockState.notClockedIn);

      await controller().perform(ClockAction.clockIn);
      final done = state() as ClockDone;
      expect(done.workerName, 'Sari');
      expect(done.action, ClockAction.clockIn);
      expect(done.atUtc, clock.nowUtc());
    });

    test(
      'code is capped at 6 digits and too-short codes are refused',
      () async {
        for (final d in '12345678'.split('')) {
          controller().addDigit(d);
        }
        expect((state() as CodeEntry).code, '123456');
        controller().clear();
        await enter('12');
        expect((state() as CodeEntry).message, ClockMessage.codeTooShort);
      },
    );

    test('5 wrong codes lock the keypad', () async {
      for (var i = 0; i < 4; i++) {
        await enter('9999');
        expect((state() as CodeEntry).message, ClockMessage.invalidCode);
      }
      await enter('9999');
      final locked = state() as CodeEntry;
      expect(locked.message, ClockMessage.locked);
      expect(locked.lockSeconds, 30);

      controller().addDigit('4');
      expect((state() as CodeEntry).code, isEmpty);
    });

    test('second tap within 30 s is reported, not recorded', () async {
      await enter('4821');
      await controller().perform(ClockAction.clockIn);
      controller().reset();
      clock.advance(const Duration(seconds: 5));
      await enter('4821');
      await controller().perform(ClockAction.clockOut);
      expect((state() as ClockInfo).message, ClockMessage.duplicate);
    });
  });

  test(
    'demo seed creates workers and flagged cases, and is idempotent',
    () async {
      final db = memoryDatabase();
      final now = ams(2026, 11, 3, 12);
      final first = await DemoSeed(db, nowUtc: now).run();
      expect(first.workers, demoWorkers.length);
      expect(
        first.shifts,
        await db.select(db.shifts).get().then((s) => s.length),
      );
      final open = await (db.select(
        db.shifts,
      )..where((s) => s.clockOut.isNull())).get();
      expect(open, hasLength(1));

      final second = await DemoSeed(db, nowUtc: now).run();
      expect(second.workers, 0);
      await db.close();
    },
  );
}

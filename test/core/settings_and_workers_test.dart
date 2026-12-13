import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shift_clock/core/db/app_database.dart';
import 'package:shift_clock/core/security/pin_hasher.dart';
import 'package:shift_clock/features/settings/data/settings_repository.dart';
import 'package:shift_clock/features/workers/data/worker_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  group('PIN', () {
    test('hash verifies only the right PIN and is salted', () {
      final a = PinHasher.hash('2468', iterations: 1000);
      final b = PinHasher.hash('2468', iterations: 1000);
      expect(a, isNot(contains('2468')));
      expect(a, isNot(b));
      expect(PinHasher.verify('2468', a), isTrue);
      expect(PinHasher.verify('2469', a), isFalse);
      expect(PinHasher.verify('2468', 'garbage'), isFalse);
    });

    test('settings store the PIN hashed', () async {
      final settings = SettingsRepository(db);
      expect((await settings.load()).hasPin, isFalse);
      await settings.setPin('135790');
      expect((await settings.load()).hasPin, isTrue);
      expect(await settings.verifyPin('135790'), isTrue);
      expect(await settings.verifyPin('000000'), isFalse);
      final rows = await db.select(db.settings).get();
      expect(rows.any((r) => r.value.contains('135790')), isFalse);
    });
  });

  test('settings defaults and updates', () async {
    final settings = SettingsRepository(db);
    var s = await settings.load();
    expect(s.restaurantName, 'ShiftClock');
    expect(s.localeCode, 'nl');
    expect(s.roundingMinutes, 0);
    expect(s.limits.maxOpenShift, const Duration(hours: 12));

    await settings.setRestaurantName('  Cafe de Hoek Utrecht ');
    await settings.setLocale('en');
    await settings.setRoundingMinutes(15);
    s = await settings.load();
    expect(s.restaurantName, 'Cafe de Hoek Utrecht');
    expect(s.localeCode, 'en');
    expect(s.roundingMinutes, 15);
    expect(() => settings.setRoundingMinutes(7), throwsArgumentError);
  });

  group('workers', () {
    test('codes must be 4-6 digits and unique', () async {
      final repo = WorkerRepository(db);
      await repo.add(name: 'Sari', code: '4821');
      await expectLater(
        repo.add(name: 'Dewi', code: '4821'),
        throwsA(isA<WorkerException>()),
      );
      await expectLater(
        repo.add(name: 'Dewi', code: '12a4'),
        throwsA(isA<WorkerException>()),
      );
      await expectLater(
        repo.add(name: '  ', code: '5555'),
        throwsA(isA<WorkerException>()),
      );
    });

    test('generated codes are unique and not all the same digit', () async {
      final repo = WorkerRepository(db, random: Random(1));
      final codes = <String>{};
      for (var i = 0; i < 50; i++) {
        final code = await repo.generateUniqueCode();
        expect(WorkerRepository.isValidCode(code), isTrue);
        expect(code.split('').toSet().length, greaterThan(1));
        await repo.add(name: 'W$i', code: code);
        codes.add(code);
      }
      expect(codes, hasLength(50));
    });

    test('inactive workers cannot clock in by code', () async {
      final repo = WorkerRepository(db);
      final id = await repo.add(name: 'Sari', code: '4821');
      expect(await repo.findActiveByCode('4821'), isNotNull);
      await repo.setActive(id, active: false);
      expect(await repo.findActiveByCode('4821'), isNull);
      expect(await repo.all(), hasLength(1));
    });

    test('a worker without shifts can be deleted', () async {
      final repo = WorkerRepository(db);
      final id = await repo.add(name: 'Typo', code: '1122');
      await repo.add(name: 'Sari', code: '4821');
      expect(await repo.hasShifts(id), isFalse);
      await repo.delete(id);
      expect((await repo.all()).map((w) => w.name), ['Sari']);
      // The code is free again.
      expect(await repo.isCodeTaken('1122'), isFalse);
    });

    test('a worker with shifts cannot be deleted', () async {
      final repo = WorkerRepository(db);
      final id = await repo.add(name: 'Sari', code: '4821');
      await db.into(db.shifts).insert(
        ShiftsCompanion.insert(
          workerId: id,
          clockIn: DateTime.utc(2026, 12, 1, 9),
          clockOut: Value(DateTime.utc(2026, 12, 1, 17)),
        ),
      );
      expect(await repo.hasShifts(id), isTrue);
      await expectLater(
        repo.delete(id),
        throwsA(
          isA<WorkerException>().having(
            (e) => e.error,
            'error',
            WorkerError.hasRecords,
          ),
        ),
      );
      expect(await repo.all(), hasLength(1));
    });
  });
}

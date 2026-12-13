import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/core/time/clock.dart';
import 'package:toko_frederik_clock/features/attendance/data/shift_repository.dart';
import 'package:toko_frederik_clock/features/attendance/domain/attention_rules.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_validator.dart';
import 'package:toko_frederik_clock/features/workers/data/worker_repository.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  late AppDatabase db;
  late FixedClock clock;
  late ShiftRepository repo;
  late int workerId;

  setUp(() async {
    db = memoryDatabase();
    clock = FixedClock(ams(2026, 3, 20, 12));
    repo = ShiftRepository(db, clock: clock);
    workerId = await WorkerRepository(
      db,
      clock: clock,
    ).add(name: 'Budi', code: '7310');
  });

  tearDown(() => db.close());

  ShiftDraft day(int d, {List<({DateTime start, DateTime? end})>? breaks}) =>
      ShiftDraft(
        clockIn: ams(2026, 3, d, 9),
        clockOut: ams(2026, 3, d, 17),
        breaks: breaks ?? [br(ams(2026, 3, d, 12), ams(2026, 3, d, 12, 30))],
      );

  test('manual shift is stored, marked edited and logged', () async {
    final id = await repo.addManualShift(workerId, day(10), reason: 'Paper');
    final s = (await repo.byId(id))!;
    expect(s.shift.isManuallyEdited, isTrue);
    expect(s.breaks, hasLength(1));

    final log = await repo.editLog(id);
    expect(log.single.action, 'created');
    expect(log.single.oldValues, isNull);
    expect(log.single.reason, 'Paper');
  });

  test('edit keeps old and new values in the log', () async {
    final id = await repo.addManualShift(workerId, day(10), reason: 'Paper');
    await repo.updateShift(
      id,
      ShiftDraft(clockIn: ams(2026, 3, 10, 8), clockOut: ams(2026, 3, 10, 17)),
      reason: 'Started earlier',
    );
    final s = (await repo.byId(id))!;
    expect(s.shift.clockIn.toUtc(), ams(2026, 3, 10, 8));
    expect(s.breaks, isEmpty);

    final log = (await repo.editLog(id)).last;
    final oldValues = jsonDecode(log.oldValues!) as Map<String, dynamic>;
    final newValues = jsonDecode(log.newValues) as Map<String, dynamic>;
    expect(oldValues['clockIn'], ams(2026, 3, 10, 9).toIso8601String());
    expect((oldValues['breaks'] as List), hasLength(1));
    expect(newValues['clockIn'], ams(2026, 3, 10, 8).toIso8601String());
  });

  test('fixing a forgotten clock-out removes the flag', () async {
    final id = await db
        .into(db.shifts)
        .insert(
          ShiftsCompanion.insert(
            workerId: workerId,
            clockIn: ams(2026, 3, 18, 17),
          ),
        );
    var s = (await repo.byId(id))!;
    expect(
      AttentionRules.evaluate(s, now: clock.nowUtc()).map((i) => i.type),
      contains(AttentionType.missingClockOut),
    );

    await repo.updateShift(
      id,
      ShiftDraft(clockIn: ams(2026, 3, 18, 17), clockOut: ams(2026, 3, 18, 23)),
      reason: 'Forgot to clock out',
    );
    s = (await repo.byId(id))!;
    expect(AttentionRules.evaluate(s, now: clock.nowUtc()), isEmpty);
  });

  test('invalid edit is rejected and nothing changes', () async {
    final id = await repo.addManualShift(workerId, day(10), reason: 'Paper');
    await expectLater(
      repo.updateShift(
        id,
        ShiftDraft(
          clockIn: ams(2026, 3, 10, 17),
          clockOut: ams(2026, 3, 10, 9),
        ),
        reason: 'Oops',
      ),
      throwsA(isA<ShiftValidationException>()),
    );
    expect((await repo.byId(id))!.shift.clockIn.toUtc(), ams(2026, 3, 10, 9));
    expect(await repo.editLog(id), hasLength(1));
  });

  test('a reason is required', () async {
    await expectLater(
      repo.addManualShift(workerId, day(10), reason: '  '),
      throwsArgumentError,
    );
    expect(await repo.shiftsInRange(ams(2026, 3, 1), ams(2026, 4, 1)), isEmpty);
  });

  test('voided shifts disappear from lists', () async {
    final id = await repo.addManualShift(workerId, day(10), reason: 'Paper');
    await repo.addManualShift(workerId, day(11), reason: 'Paper');
    await repo.voidShift(id, reason: 'Duplicate');
    final list = await repo.shiftsInRange(ams(2026, 3, 1), ams(2026, 4, 1));
    expect(list.map((s) => s.id), isNot(contains(id)));
    expect(list, hasLength(1));
  });

  test('month range uses local start date (midnight crossing)', () async {
    // Starts 31 March 22:00, ends 1 April 02:00 -> belongs to March.
    clock.now = ams(2026, 4, 5, 12);
    await repo.addManualShift(
      workerId,
      ShiftDraft(clockIn: ams(2026, 3, 31, 22), clockOut: ams(2026, 4, 1, 2)),
      reason: 'Paper',
    );
    final march = Amsterdam.monthRangeUtc(2026, 3);
    final april = Amsterdam.monthRangeUtc(2026, 4);
    expect(await repo.shiftsInRange(march.start, march.end), hasLength(1));
    expect(await repo.shiftsInRange(april.start, april.end), isEmpty);
  });
}

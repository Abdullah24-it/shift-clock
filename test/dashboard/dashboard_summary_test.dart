import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/features/attendance/domain/attention_rules.dart';
import 'package:toko_frederik_clock/features/dashboard/domain/dashboard_summary.dart';
import 'package:toko_frederik_clock/features/settings/data/settings_repository.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  Worker worker(int id, String name, {bool active = true}) => Worker(
    id: id,
    name: name,
    code: '100$id',
    isActive: active,
    createdAt: ams(2026, 1, 1),
  );

  final sari = worker(1, 'Sari');
  final budi = worker(2, 'Budi');
  final now = ams(2026, 3, 10, 14);

  DashboardSummary compute(List shifts, {List<Worker>? workers}) =>
      DashboardSummary.compute(
        workers: workers ?? [sari, budi],
        shifts: [...shifts],
        now: now,
        settings: const AppSettings(),
      );

  test('running shift counts today up to now; break running shows', () {
    final s = compute([
      // Sari: 09:00 until now (14:00), on break since 13:30.
      shiftOf(
        id: 1,
        clockIn: ams(2026, 3, 10, 9),
        breaks: [br(ams(2026, 3, 10, 13, 30))],
      ),
    ]);
    final row = s.rows.firstWhere((r) => r.worker.id == 1);
    expect(row.isClockedIn, isTrue);
    expect(row.isOnBreak, isTrue);
    expect(row.today, const Duration(hours: 4, minutes: 30));
    expect(s.todayTotal, const Duration(hours: 4, minutes: 30));
  });

  test('month total adds finished shifts, flagged ones are excluded', () {
    final ok = shiftOf(
      id: 1,
      clockIn: ams(2026, 3, 2, 9),
      clockOut: ams(2026, 3, 2, 15),
      breaks: [br(ams(2026, 3, 2, 12), ams(2026, 3, 2, 12, 30))],
    );
    final longBreak = shiftOf(
      id: 2,
      clockIn: ams(2026, 3, 3, 9),
      clockOut: ams(2026, 3, 3, 17),
      breaks: [br(ams(2026, 3, 3, 12), ams(2026, 3, 3, 15))],
    );
    final lastMonth = shiftOf(
      id: 3,
      clockIn: ams(2026, 2, 27, 9),
      clockOut: ams(2026, 2, 27, 15),
    );
    final s = compute([ok, longBreak, lastMonth]);
    final row = s.rows.firstWhere((r) => r.worker.id == 1);
    expect(row.month, const Duration(hours: 5, minutes: 30));
    expect(s.attention.single.evaluation.shift.id, 2);
  });

  test('forgotten clock-out is listed, not counted and not "working"', () {
    final s = compute([shiftOf(id: 1, clockIn: ams(2026, 3, 9, 17))]);
    final row = s.rows.firstWhere((r) => r.worker.id == 1);
    expect(row.isClockedIn, isFalse);
    expect(row.month, Duration.zero);
    expect(
      s.attention.single.evaluation.issues.map((i) => i.type),
      contains(AttentionType.missingClockOut),
    );
  });

  test('blocking issues are listed before soft warnings', () {
    final soft = shiftOf(
      id: 1,
      clockIn: ams(2026, 3, 1, 9),
      clockOut: ams(2026, 3, 1, 17),
    );
    final hard = shiftOf(id: 2, clockIn: ams(2026, 3, 8, 9));
    final s = compute([soft, hard]);
    expect(s.attention.map((a) => a.evaluation.shift.id), [2, 1]);
    expect(s.attentionCount, 2);
  });

  test('inactive workers only show when they have hours this month', () {
    final gone = worker(3, 'Dewi', active: false);
    final s = compute(const [], workers: [sari, gone]);
    expect(s.rows.map((r) => r.worker.name), ['Sari']);
  });
}

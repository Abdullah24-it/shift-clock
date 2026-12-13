import '../../../core/db/app_database.dart';
import '../../../core/time/amsterdam.dart';
import '../../attendance/domain/attention_rules.dart';
import '../../attendance/domain/shift_calculator.dart';
import '../../attendance/domain/shift_with_breaks.dart';
import '../../settings/data/settings_repository.dart';

class WorkerTotals {
  const WorkerTotals({
    required this.worker,
    required this.today,
    required this.month,
    this.currentShift,
  });

  final Worker worker;

  /// Paid time today so far (running shift measured up to now).
  final Duration today;

  /// Paid time this calendar month so far.
  final Duration month;

  /// The shift the worker is on right now, if any.
  final ShiftWithBreaks? currentShift;

  bool get isClockedIn => currentShift != null;
  bool get isOnBreak => currentShift?.isOnBreak ?? false;
}

class AttentionItem {
  const AttentionItem(this.evaluation, this.worker);

  final ShiftEvaluation evaluation;
  final Worker worker;

  bool get isBlocking => evaluation.hasBlockingIssue;
}

/// Everything the admin dashboard shows, computed from plain data.
class DashboardSummary {
  const DashboardSummary({
    required this.rows,
    required this.attention,
    required this.todayTotal,
  });

  /// Active workers, plus inactive ones that still have time this month.
  final List<WorkerTotals> rows;

  /// Shifts with issues: blocking first, then oldest first.
  final List<AttentionItem> attention;
  final Duration todayTotal;

  int get attentionCount => attention.length;

  static DashboardSummary compute({
    required List<Worker> workers,
    required List<ShiftWithBreaks> shifts,
    required DateTime now,
    required AppSettings settings,
  }) {
    final today = Amsterdam.dayOf(now);
    final byWorker = {for (final w in workers) w.id: w};
    final todayPaid = <int, Duration>{};
    final month = <int, Duration>{};
    final current = <int, ShiftWithBreaks>{};
    final attention = <AttentionItem>[];

    for (final s in shifts) {
      final worker = byWorker[s.shift.workerId];
      if (worker == null) continue;
      final e = ShiftEvaluation.of(
        s,
        now: now,
        limits: settings.limits,
        roundingMinutes: settings.roundingMinutes,
      );
      if (e.issues.isNotEmpty) attention.add(AttentionItem(e, worker));

      // A running shift without problems counts up to now.
      final running = s.isOpen && e.issues.isEmpty;
      if (running) current[worker.id] = s;
      final paid = e.countsInTotals
          ? e.totals!.paid
          : running
          ? ShiftCalculator.forShift(
              s,
              now: now,
              roundingMinutes: settings.roundingMinutes,
            )!.paid
          : null;
      if (paid == null) continue;

      final day = s.businessDay;
      if (day == today) {
        todayPaid.update(worker.id, (d) => d + paid, ifAbsent: () => paid);
      }
      if (day.year == today.year && day.month == today.month) {
        month.update(worker.id, (d) => d + paid, ifAbsent: () => paid);
      }
    }

    attention.sort((a, b) {
      if (a.isBlocking != b.isBlocking) return a.isBlocking ? -1 : 1;
      return a.evaluation.shift.shift.clockIn.compareTo(
        b.evaluation.shift.shift.clockIn,
      );
    });

    final rows = [
      for (final w in workers)
        if (w.isActive || month.containsKey(w.id))
          WorkerTotals(
            worker: w,
            today: todayPaid[w.id] ?? Duration.zero,
            month: month[w.id] ?? Duration.zero,
            currentShift: current[w.id],
          ),
    ];
    return DashboardSummary(
      rows: rows,
      attention: attention,
      todayTotal: todayPaid.values.fold(Duration.zero, (a, b) => a + b),
    );
  }
}

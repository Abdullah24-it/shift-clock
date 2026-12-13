import '../../../core/db/app_database.dart';
import '../../attendance/domain/attention_rules.dart';
import '../../attendance/domain/shift_with_breaks.dart';
import '../../settings/data/settings_repository.dart';

/// One shift in a worker's month.
class ReportLine {
  const ReportLine(this.evaluation);

  final ShiftEvaluation evaluation;

  ShiftWithBreaks get shift => evaluation.shift;
  DateTime get day => shift.businessDay;

  /// False while open or flagged: then it is not in the totals.
  bool get counted => evaluation.countsInTotals;
}

class WorkerMonth {
  WorkerMonth(this.worker, this.lines);

  final Worker worker;

  /// Oldest first.
  final List<ReportLine> lines;

  Iterable<ReportLine> get _counted => lines.where((l) => l.counted);

  int get shiftCount => _counted.length;
  Duration get total => _sum((l) => l.evaluation.totals!.total);
  Duration get breaks => _sum((l) => l.evaluation.totals!.breaks);

  /// Sum of the per-shift (rounded) paid time.
  Duration get paid => _sum((l) => l.evaluation.totals!.paid);

  int get notCountedCount => lines.length - shiftCount;

  Duration _sum(Duration Function(ReportLine) f) =>
      _counted.fold(Duration.zero, (a, l) => a + f(l));
}

/// Paid hours per worker for one calendar month (Amsterdam time),
/// as sent to the accountant.
class MonthlyReport {
  MonthlyReport({
    required this.year,
    required this.month,
    required this.restaurantName,
    required this.generatedAt,
    required this.roundingMinutes,
    required this.workers,
  });

  final int year;
  final int month;
  final String restaurantName;
  final DateTime generatedAt;
  final int roundingMinutes;

  /// Alphabetical.
  final List<WorkerMonth> workers;

  /// Shifts in this month that are open or need fixing (not in the totals).
  int get needsFixingCount => workers.fold(0, (n, w) => n + w.notCountedCount);

  Duration get paidTotal => workers.fold(Duration.zero, (a, w) => a + w.paid);

  static MonthlyReport build({
    required int year,
    required int month,
    required List<Worker> workers,
    required List<ShiftWithBreaks> shifts,
    required DateTime now,
    required AppSettings settings,
  }) {
    final lines = <int, List<ReportLine>>{};
    for (final s in shifts) {
      final day = s.businessDay;
      if (day.year != year || day.month != month) continue;
      lines
          .putIfAbsent(s.shift.workerId, () => [])
          .add(
            ReportLine(
              ShiftEvaluation.of(
                s,
                now: now,
                limits: settings.limits,
                roundingMinutes: settings.roundingMinutes,
              ),
            ),
          );
    }

    final result =
        [
          for (final w in workers)
            if (lines.containsKey(w.id) || w.isActive)
              WorkerMonth(
                w,
                (lines[w.id] ?? [])..sort(
                  (a, b) =>
                      a.shift.shift.clockIn.compareTo(b.shift.shift.clockIn),
                ),
              ),
        ]..sort(
          (a, b) => a.worker.name.toLowerCase().compareTo(
            b.worker.name.toLowerCase(),
          ),
        );

    return MonthlyReport(
      year: year,
      month: month,
      restaurantName: settings.restaurantName,
      generatedAt: now,
      roundingMinutes: settings.roundingMinutes,
      workers: result,
    );
  }
}

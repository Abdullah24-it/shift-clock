import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/providers.dart';
import '../../attendance/domain/shift_with_breaks.dart';
import '../../dashboard/domain/dashboard_summary.dart';
import '../../reports/domain/monthly_report.dart';

/// "Now", refreshed every 30 seconds so running shifts and flags update.
final nowTickerProvider = StreamProvider<DateTime>((ref) async* {
  final clock = ref.watch(clockProvider);
  yield clock.nowUtc();
  yield* Stream.periodic(const Duration(seconds: 30), (_) => clock.nowUtc());
});

final workersProvider = StreamProvider<List<Worker>>(
  (ref) => ref.watch(workerRepositoryProvider).watchAll(),
);

/// Every non-voided shift. A restaurant has a few thousand per year at most,
/// so evaluating them all in memory keeps the logic simple and consistent.
final allShiftsProvider = StreamProvider<List<ShiftWithBreaks>>(
  (ref) => ref
      .watch(shiftRepositoryProvider)
      .watchShiftsInRange(DateTime.utc(2000), DateTime.utc(2100)),
);

final dashboardProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final workers = ref.watch(workersProvider);
  final shifts = ref.watch(allShiftsProvider);
  final settings = ref.watch(settingsProvider);
  final now = ref.watch(nowTickerProvider);
  for (final v in [workers, shifts, settings, now]) {
    if (v.hasError) return AsyncValue.error(v.error!, v.stackTrace!);
  }
  if (!workers.hasValue ||
      !shifts.hasValue ||
      !settings.hasValue ||
      !now.hasValue) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(
    DashboardSummary.compute(
      workers: workers.requireValue,
      shifts: shifts.requireValue,
      now: now.requireValue,
      settings: settings.requireValue,
    ),
  );
});

/// Monthly report for the month starting at [month] (local, first day).
/// Null while data is loading.
final monthlyReportProvider = Provider.family<MonthlyReport?, DateTime>((
  ref,
  month,
) {
  final workers = ref.watch(workersProvider).value;
  final shifts = ref.watch(allShiftsProvider).value;
  final settings = ref.watch(settingsProvider).value;
  final now = ref.watch(nowTickerProvider).value;
  if (workers == null || shifts == null || settings == null || now == null) {
    return null;
  }
  return MonthlyReport.build(
    year: month.year,
    month: month.month,
    workers: workers,
    shifts: shifts,
    now: now,
    settings: settings,
  );
});

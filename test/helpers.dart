import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_with_breaks.dart';

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Local Amsterdam wall-clock time as a UTC instant.
DateTime ams(int y, int m, int d, [int h = 0, int min = 0]) =>
    Amsterdam.fromLocal(y, m, d, h, min);

TimeRange br(DateTime start, [DateTime? end]) => (start: start, end: end);

ShiftWithBreaks shiftOf({
  int id = 1,
  required DateTime clockIn,
  DateTime? clockOut,
  List<TimeRange> breaks = const [],
  DateTime? acknowledgedAt,
}) => ShiftWithBreaks(
  Shift(
    id: id,
    workerId: 1,
    clockIn: clockIn,
    clockOut: clockOut,
    isManuallyEdited: false,
    attentionAcknowledgedAt: acknowledgedAt,
    voidedAt: null,
    note: null,
  ),
  [
    for (var i = 0; i < breaks.length; i++)
      BreakEntry(
        id: i + 1,
        shiftId: id,
        breakStart: breaks[i].start,
        breakEnd: breaks[i].end,
      ),
  ],
);

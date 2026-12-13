import '../../../core/db/app_database.dart';
import '../../../core/time/amsterdam.dart';

/// A start/end pair; `end == null` means still running.
typedef TimeRange = ({DateTime start, DateTime? end});

class ShiftWithBreaks {
  ShiftWithBreaks(this.shift, List<BreakEntry> breaks)
    : breaks = List.unmodifiable(
        [...breaks]..sort((a, b) => a.breakStart.compareTo(b.breakStart)),
      );

  final Shift shift;

  /// Sorted by start.
  final List<BreakEntry> breaks;

  int get id => shift.id;
  bool get isOpen => shift.clockOut == null;

  BreakEntry? get openBreak {
    for (final b in breaks) {
      if (b.breakEnd == null) return b;
    }
    return null;
  }

  bool get isOnBreak => isOpen && openBreak != null;

  /// The Amsterdam calendar day the shift started on; the shift belongs here.
  DateTime get businessDay => Amsterdam.dayOf(shift.clockIn);

  List<TimeRange> get breakRanges => [
    for (final b in breaks) (start: b.breakStart, end: b.breakEnd),
  ];

  /// Most recent clock event (used for the double-tap guard).
  DateTime get lastEventAt {
    var latest = shift.clockOut ?? shift.clockIn;
    for (final b in breaks) {
      for (final t in [b.breakStart, b.breakEnd]) {
        if (t != null && t.isAfter(latest)) latest = t;
      }
    }
    return latest;
  }
}

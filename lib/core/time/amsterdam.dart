import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// All times are stored as UTC instants and shown in Europe/Amsterdam,
/// regardless of the tablet's own time-zone setting.
// latest_all includes zone links; Europe/Amsterdam is a link in tzdata.
abstract final class Amsterdam {
  static tz.Location? _location;

  static tz.Location get location {
    final loc = _location;
    if (loc == null) {
      throw StateError('Call Amsterdam.init() at startup.');
    }
    return loc;
  }

  static void init() {
    if (_location != null) return;
    tzdata.initializeTimeZones();
    _location = tz.getLocation('Europe/Amsterdam');
  }

  static tz.TZDateTime toLocal(DateTime instant) =>
      tz.TZDateTime.from(instant, location);

  /// The local calendar date of [instant], as a date-only DateTime
  /// (midnight, no time zone meaning). A shift belongs to this day.
  static DateTime dayOf(DateTime instant) {
    final l = toLocal(instant);
    return DateTime(l.year, l.month, l.day);
  }

  /// UTC instant of local midnight at the start of [year]-[month]-[day].
  static DateTime startOfDayUtc(int year, int month, int day) =>
      fromLocal(year, month, day);

  /// [start, end) in UTC covering the local calendar month.
  static ({DateTime start, DateTime end}) monthRangeUtc(int year, int month) =>
      (start: fromLocal(year, month, 1), end: fromLocal(year, month + 1, 1));

  /// Builds a UTC instant from a local Amsterdam wall-clock time.
  /// Day/month overflow is normalised (e.g. day 32 = next month).
  static DateTime fromLocal(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) {
    final local = tz.TZDateTime(location, year, month, day, hour, minute);
    // Plain DateTime, so values compare equal to what the database returns.
    return DateTime.fromMillisecondsSinceEpoch(
      local.millisecondsSinceEpoch,
      isUtc: true,
    );
  }
}

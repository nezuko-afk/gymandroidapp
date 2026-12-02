import 'package:intl/intl.dart';

/// The backend stores dates and datetimes in IST ("YYYY-MM-DD" and
/// "YYYY-MM-DD HH:mm:ss"), whatever the phone's own time zone is.
abstract final class Ist {
  static const offset = Duration(hours: 5, minutes: 30);
  static final _date = DateFormat('yyyy-MM-dd');
  static final _dateTime = DateFormat('yyyy-MM-dd HH:mm:ss');

  /// Wall-clock time in India, as a UTC-flagged DateTime (safe to format).
  static DateTime now([DateTime? at]) => (at ?? DateTime.now()).toUtc().add(offset);

  static String today([DateTime? at]) => _date.format(now(at));
  static String stamp([DateTime? at]) => _dateTime.format(now(at));
  static String date(DateTime d) => _date.format(d);
  static DateTime parseDate(String s) =>
      DateTime.utc(int.parse(s.substring(0, 4)), int.parse(s.substring(5, 7)), int.parse(s.substring(8, 10)));

  /// Monday of the IST week containing [day].
  static DateTime weekStart(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day).subtract(Duration(days: day.weekday - 1));

  static int minutesOfDay([DateTime? at]) {
    final n = now(at);
    return n.hour * 60 + n.minute;
  }

  static int hhmmToMinutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p.length > 1 ? p[1] : '0');
  }
}

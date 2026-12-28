// تحديد «اليوم» كما يعيشه الشخص: من ينام الواحدة ليلًا يبقى في يومه حتى ينام.
import '../models/profile.dart';

class DayMoment {
  const DayMoment(this.date, this.minute);
  final DateTime date;

  /// الدقيقة من بداية [date]، وقد تتجاوز 1440.
  final int minute;

  String get key => dayKey(date);
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOfKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

DayMoment momentOf(DateTime now, Profile p) {
  final minute = now.hour * 60 + now.minute;
  final today = DateTime(now.year, now.month, now.day);
  if (p.sleep > 1440 && minute < p.sleep - 1440) {
    return DayMoment(addDays(today, -1), minute + 1440);
  }
  return DayMoment(today, minute);
}

/// بداية الأسبوع (السبت) الذي يقع فيه [d].
DateTime weekStart(DateTime d) => addDays(d, -((d.weekday + 1) % 7));

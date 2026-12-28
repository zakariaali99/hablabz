// صياغة الأرقام والأوقات بالعربية.

const weekDays = [
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

/// موقع اليوم في أسبوع يبدأ بالسبت.
int weekIndex(DateTime d) => (d.weekday + 1) % 7;

String shortDay(int i) => weekDays[i].replaceFirst('ال', '');

/// 1769 تصبح 1,769
String grouped(num n) => n.round().toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

String kcalText(num v) {
  final n = v.round();
  if (n == 1) return 'سعرة';
  if (n == 2) return 'سعرتان';
  return n >= 3 && n <= 10 ? '$n سعرات' : '${grouped(n)} سعرة';
}

String minutesText(num v) {
  final n = v.round();
  if (n == 1) return 'دقيقة';
  if (n == 2) return 'دقيقتان';
  return n >= 3 && n <= 10 ? '$n دقائق' : '$n دقيقة';
}

/// الكلمة وحدها، لمّا يظهر الرقم منفصلًا فوقها.
String minutesWord(int n) => n >= 3 && n <= 10 ? 'دقائق' : 'دقيقة';

String stepsText(num v) => '${grouped(v)} خطوة';

String daysText(int n) => switch (n) {
  0 => 'لا أيام',
  1 => 'يوم',
  2 => 'يومان',
  >= 3 && <= 10 => '$n أيام',
  _ => '$n يومًا',
};

/// 435 دقيقة تصبح 7:15 ص
String clockText(int minutes) {
  final t = minutes % 1440, h = t ~/ 60, m = t % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'ص' : 'م'}';
}

String durationText(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return minutesText(m);
  final hours = h == 1
      ? 'ساعة'
      : h == 2
      ? 'ساعتان'
      : '$h ساعات';
  if (m == 0) return hours;
  return m == 30 ? '$hours ونصف' : '$hours و${minutesText(m)}';
}

/// مؤقت التمرين: 75 تصبح 1:15
String timerText(double seconds) {
  final t = seconds.ceil();
  return t >= 60 ? '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}' : '$t';
}

String trimNumber(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

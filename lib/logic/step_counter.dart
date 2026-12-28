// حساس الهاتف يعطي مجموع الخطوات منذ تشغيل الجهاز، لا خطوات اليوم.
// هنا نحوّل الفرق بين قراءتين إلى خطوات، ونوزعها على الأيام التي مرّت بينهما.
import 'dart:math';

import '../models/profile.dart';
import 'day_clock.dart';

/// الفرق بين قراءتين. إن أُعيد تشغيل الهاتف بدأ العدّ من صفر.
int stepsBetween(int last, int now) => now >= last ? now - last : now;

/// يوزّع [steps] على الأيام حسب دقائق اليقظة بين القراءتين.
/// التوزيع تقديري إن لم يُفتح التطبيق أيامًا، ودقيق داخل اليوم الواحد.
Map<String, int> spreadSteps(int steps, DateTime from, DateTime to, Profile p) {
  final end = momentOf(to, p);
  if (steps <= 0) return {};
  if (!from.isBefore(to) || momentOf(from, p).key == end.key) {
    return {end.key: steps};
  }
  final awake = <String, int>{};
  for (
    var d = momentOf(from, p).date;
    !d.isAfter(end.date);
    d = addDays(d, 1)
  ) {
    final wake = DateTime(d.year, d.month, d.day, 0, p.wake);
    final sleep = DateTime(d.year, d.month, d.day, 0, p.sleep);
    final a = from.isAfter(wake) ? from : wake;
    final b = to.isBefore(sleep) ? to : sleep;
    awake[dayKey(d)] = max(0, b.difference(a).inMinutes);
  }
  final total = awake.values.fold(0, (a, b) => a + b);
  if (total == 0) return {end.key: steps};
  final out = <String, int>{};
  var given = 0;
  for (final e in awake.entries) {
    if (e.key == end.key) continue;
    final n = (steps * e.value / total).round();
    if (n > 0) out[e.key] = n;
    given += n;
  }
  if (steps - given > 0) out[end.key] = steps - given;
  return out;
}

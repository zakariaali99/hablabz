// الرسوم: منحنى اليوم، وأعمدة الأسبوع، وخط الوزن، وحلقة الجدول.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../logic/coach.dart';
import '../logic/text.dart';
import '../theme.dart';

/// يكتب نصًا داخل الرسم. [align]: صفر يبدأ من x يمينًا، ونصف في الوسط، وواحد ينتهي عند x يسارًا.
void _text(
  Canvas canvas,
  String text,
  Offset at,
  double align, {
  double size = 13,
  Color color = C.soft,
  FontWeight weight = FontWeight.w400,
  Color? behind, // خلفية تفصل النص عن خط يمر تحته
}) {
  final p = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: fontName,
        fontSize: size,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
  final corner = Offset(at.dx - p.width * (1 - align), at.dy - p.height);
  if (behind != null) {
    canvas.drawRect(
      (corner & p.size).inflate(2).deflate(1),
      Paint()..color = behind,
    );
  }
  p.paint(canvas, corner);
}

void _dashes(
  Canvas canvas,
  List<Offset> points,
  Paint paint,
  double on,
  double off,
) {
  final path = Path()..addPolygon(points, false);
  for (final m in path.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += on + off) {
      canvas.drawPath(m.extractPath(d, min(d + on, m.length)), paint);
    }
  }
}

/// حرق الحركة خلال اليوم مقارنة بالمتوقع. الوقت من اليمين إلى اليسار.
class DayCurve extends StatelessWidget {
  const DayCurve(this.coach, {super.key});
  final Coach coach;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'حرق الحركة خلال اليوم: ${kcalText(coach.burn)} من ${kcalText(coach.target)}',
    child: SizedBox(
      height: 176,
      width: double.infinity,
      child: CustomPaint(painter: _DayPainter(coach)),
    ),
  );
}

class _DayPainter extends CustomPainter {
  _DayPainter(this.c);
  final Coach c;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, p = c.profile;
    final top = max(c.target.toDouble(), c.burn) * 1.12;
    double x(num t) => w - 24 - c.dayPart(t).clamp(0.0, 1.0) * (w - 48);
    double y(double v) => h - 34 - v / top * (h - 58);

    final ty = y(c.target.toDouble());
    canvas.drawLine(
      Offset(24, ty),
      Offset(w - 24, ty),
      Paint()..color = Colors.white24,
    );
    _text(
      canvas,
      'هدفك ${c.target}',
      Offset(w - 24, ty - 3),
      0,
      color: const Color(0xFFC9DBD5),
    );
    _dashes(
      canvas,
      [
        for (var t = p.wake; t <= p.sleep; t += 15)
          Offset(x(t), y(c.expectedAt(t))),
      ],
      Paint()
        ..color = C.onDark
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6,
      2,
      5,
    );

    final end = c.now.clamp(p.wake + 1, p.sleep);
    final raw = [
      for (var t = p.wake; t < end; t += 8) c.burnAt(min(t, c.now)),
      c.burn,
    ];
    final points = <Offset>[];
    var highest = 0.0;
    for (var i = 0; i < raw.length; i++) {
      // متوسط متحرك يخفف الزوايا، مع بقاء آخر نقطة على قيمتها الحقيقية.
      final near = raw.sublist(max(0, i - 3), min(raw.length, i + 4));
      final v = i == 0 || i == raw.length - 1
          ? raw[i]
          : near.reduce((a, b) => a + b) / near.length;
      highest = max(highest, min(v, c.burn));
      points.add(
        Offset(x(i == raw.length - 1 ? end : p.wake + i * 8), y(highest)),
      );
    }
    final line = Path()..addPolygon(points, false);
    final area = Path()
      ..addPolygon([
        Offset(points.first.dx, h - 34),
        ...points,
        Offset(points.last.dx, h - 34),
      ], true);
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, points.last.dy),
            Offset(0, h - 34),
            [const Color(0x6BE9A23B), const Color(0x00E9A23B)],
          ),
      )
      ..drawPath(
        line,
        Paint()
          ..color = C.glow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(points.last, 10, Paint()..color = const Color(0x47F3BD6C))
      ..drawCircle(points.last, 5, Paint()..color = Colors.white);

    final by = h - 6;
    _text(canvas, clockText(p.wake), Offset(w - 24, by), 0, color: C.onDark);
    _text(canvas, clockText(p.sleep), Offset(24, by), 1, color: C.onDark);
    if (end - p.wake > 210 && p.sleep - end > 225) {
      _text(
        canvas,
        'الآن',
        Offset(points.last.dx, by),
        .5,
        color: Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_DayPainter old) => true;
}

/// أعمدة الأسبوع من السبت إلى الجمعة. القيمة null ليوم بلا سجل.
class WeekBars extends StatelessWidget {
  const WeekBars({
    super.key,
    required this.values,
    required this.goals,
    required this.today,
    required this.label,
    required this.format,
  });

  final List<double?> values;
  final List<int?> goals;
  final int today;
  final String label;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      label,
      for (var i = 0; i < 7; i++)
        if (values[i] != null) '${weekDays[i]} ${grouped(values[i]!)}',
    ].join('، '),
    child: SizedBox(
      height: 212,
      width: double.infinity,
      child: CustomPaint(painter: _BarsPainter(this)),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.d);
  final WeekBars d;

  @override
  void paint(Canvas canvas, Size size) {
    final goal = d.goals[d.today]!;
    final top = [
      goal * 1.25,
      for (final v in d.values)
        if (v != null) v * 1.12,
    ].reduce(max);
    final slot = size.width / 7;
    const base = 176.0;
    double x(int i) => size.width - slot * (i + .5);
    double y(double v) => base - v / top * 146;

    final gy = y(goal.toDouble());
    _dashes(
      canvas,
      [Offset(size.width, gy), Offset(0, gy)],
      Paint()
        ..color = C.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
      3,
      5,
    );
    for (var i = 0; i < 7; i++) {
      final v = d.values[i];
      if (v != null) {
        final r = Rect.fromLTRB(
          x(i) - 13,
          min(y(v), base - 3),
          x(i) + 13,
          base,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(min(8, r.height / 2))),
          Paint()
            ..color = v >= (d.goals[i] ?? goal)
                ? C.teal
                : const Color(0xFFA8C4BA),
        );
        _text(
          canvas,
          d.format(v),
          Offset(x(i), r.top - 3),
          .5,
          size: 12.5,
          color: C.ink,
          weight: FontWeight.w500,
          behind: C.bg,
        );
      }
      final now = i == d.today;
      _text(
        canvas,
        shortDay(i),
        Offset(x(i), 206),
        .5,
        size: 12.5,
        color: now ? C.ink : C.soft,
        weight: now ? FontWeight.w600 : FontWeight.w400,
      );
    }
    // نكتب الهدف في الجهة الفارغة من الأسبوع.
    final left = d.today < 5;
    _text(
      canvas,
      'الهدف ${grouped(goal)}',
      Offset(left ? 0 : size.width, gy - 3),
      left ? 1 : 0,
      color: const Color(0xFF7D5410),
    );
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}

class WeightLine extends StatelessWidget {
  const WeightLine({super.key, required this.values, required this.from});
  final List<double> values;
  final String from; // وصف أول نقطة

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'الوزن: ${values.map(trimNumber).join('، ')}',
    child: SizedBox(
      height: 206,
      width: double.infinity,
      child: CustomPaint(painter: _WeightPainter(values, from)),
    ),
  );
}

class _WeightPainter extends CustomPainter {
  _WeightPainter(this.v, this.from);
  final List<double> v;
  final String from;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = v.reduce(min) - .8, hi = v.reduce(max) + .6;
    final points = [
      for (var i = 0; i < v.length; i++)
        Offset(
          size.width - 34 - i * (size.width - 68) / (v.length - 1),
          34 + (hi - v[i]) / (hi - lo) * 128,
        ),
    ];
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = C.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    for (final (i, p) in points.indexed) {
      final last = i == v.length - 1;
      canvas
        ..drawCircle(p, 6.5, Paint()..color = last ? C.amber : C.teal)
        ..drawCircle(p, 4, Paint()..color = last ? C.amber : Colors.white);
      _text(
        canvas,
        v[i].toStringAsFixed(1),
        Offset(p.dx, p.dy - 10),
        .5,
        size: 14,
        color: C.ink,
        weight: FontWeight.w500,
      );
    }
    _text(canvas, from, Offset(size.width - 6, 204), 0);
    _text(canvas, 'الآن', const Offset(34, 204), .5);
  }

  @override
  bool shouldRepaint(_WeightPainter old) => old.v != v;
}

/// حلقة يوم في الجدول: الرقم دقائق اليوم، والقوس ما أُنجز منها.
class DayRing extends StatelessWidget {
  const DayRing({super.key, required this.minutes, required this.done});
  final int minutes;
  final double done;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 38,
    child: CustomPaint(
      painter: _RingPainter(minutes == 0, done.clamp(0, 1)),
      child: Center(
        child: Text(
          minutes == 0 ? '' : '$minutes',
          textScaler: TextScaler.noScaling,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.rest, this.done);
  final bool rest;
  final double done;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 2,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = rest ? C.line : const Color(0xFFC3D3CC);
    if (rest) {
      for (var i = 0; i < 14; i++) {
        canvas.drawArc(r, i * pi / 7, .12, false, p);
      }
      return;
    }
    canvas.drawArc(r, 0, 2 * pi, false, p);
    if (done > 0) {
      canvas.drawArc(r, -pi / 2, -2 * pi * done, false, p..color = C.teal);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.done != done || old.rest != rest;
}

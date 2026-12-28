// الألوان والخط وأحجام النصوص في مكان واحد.
import 'package:material_ui/material_ui.dart';

abstract final class C {
  static const pine = Color(0xFF0E3B36);
  static const deep = Color(0xFF092A27);
  static const teal = Color(0xFF2D7468);
  static const ink = Color(0xFF10302C);
  static const soft = Color(0xFF58706A);
  static const bg = Color(0xFFEFF3F0);
  static const line = Color(0xFFDCE5E0);
  static const pale = Color(0xFFDFE9E4);
  static const amber = Color(0xFFE9A23B);
  static const glow = Color(0xFFF3BD6C);
  static const onAmber = Color(0xFF241603);
  static const onDark = Color(0xFFA9C4BD); // نص ثانوي فوق الأخضر
}

const fontName = 'PlexArabic';

abstract final class T {
  static const h1 = TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static const h2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.5,
  );
  static const bold = TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600);
  static const soft = TextStyle(fontSize: 15, color: C.soft);
  static const small = TextStyle(fontSize: 14, color: C.soft, height: 1.5);

  /// الأرقام الكبيرة: خط رفيع وأرقام متساوية العرض حتى لا تهتز مع المؤقت.
  static TextStyle number(double size, {Color? color}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w300,
    height: 1.15,
    color: color,
    letterSpacing: -.5,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// خلفية الشاشات الداكنة.
const darkGlow = RadialGradient(
  center: Alignment(0, -.3),
  radius: 1.1,
  colors: [Color(0xFF1F6158), C.pine, C.deep],
  stops: [0, .55, 1],
);
const stageGlow = RadialGradient(
  radius: .8,
  colors: [Color(0xFF256B61), C.pine, C.deep],
  stops: [0, .68, 1],
);

ThemeData appTheme() => ThemeData(
  fontFamily: fontName,
  scaffoldBackgroundColor: C.bg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: C.teal,
    primary: C.pine,
    secondary: C.amber,
    surface: C.bg,
    onSurface: C.ink,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 16, height: 1.55, color: C.ink),
  ),
  sliderTheme: const SliderThemeData(
    trackHeight: 6,
    activeTrackColor: C.teal,
    inactiveTrackColor: C.line,
    overlayColor: Color(0x1F2D7468),
    thumbShape: _RingThumb(),
    trackShape: _FullTrack(),
    activeTickMarkColor: Colors.transparent,
    inactiveTickMarkColor: Colors.transparent,
  ),
);

/// مقبض أبيض بإطار أخضر كما في التصميم.
class _RingThumb extends SliderComponentShape {
  const _RingThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(center, 14, Paint()..color = C.teal)
      ..drawCircle(center, 7, Paint()..color = Colors.white);
  }
}

/// مسار بعرض البطاقة كله، بلا هامش جانبي.
class _FullTrack extends RoundedRectSliderTrackShape {
  const _FullTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final h = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx + 14,
      offset.dy + (parentBox.size.height - h) / 2,
      parentBox.size.width - 28,
      h,
    );
  }
}

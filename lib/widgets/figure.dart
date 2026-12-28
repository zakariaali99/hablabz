// المجسّم المتحرك: صورة واحدة فيها كل لقطات التمرين، نعرض منها لقطة بعد أخرى.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/profile.dart';

String _folder(Sex sex) => 'assets/figure/${sex == Sex.male ? 'm' : 'f'}';

/// صورة ثابتة للتمرين، للبطاقات والقوائم.
class FigureStill extends StatelessWidget {
  const FigureStill(this.id, {super.key, required this.sex, this.zoom = 1});
  final String id;
  final Sex sex;
  final double zoom;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scale: zoom,
    child: Image.asset(
      '${_folder(sex)}/${id}_still.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

class _Sheet {
  const _Sheet(this.frames, this.columns, this.speed, {this.loops = false});
  final int frames;
  final int columns;
  final double speed; // سرعة الدوران بالراديان في الثانية

  /// دورة كاملة. غير ذلك نصف حركة نعكسها ذهابًا وإيابًا.
  final bool loops;

  int frameAt(double seconds) {
    final phase = seconds * speed % (2 * pi);
    if (loops) return (phase / (2 * pi) * frames).floor() % frames;
    final half = phase <= pi ? phase : 2 * pi - phase;
    return (half / pi * (frames - 1)).round();
  }
}

const _sheets = {
  'rope': _Sheet(24, 6, 4.3, loops: true),
  'run': _Sheet(24, 6, 9.5, loops: true),
  'walk': _Sheet(24, 6, 5.6, loops: true),
  'squat': _Sheet(28, 7, 2),
  'push': _Sheet(28, 7, 2.1),
  'plank': _Sheet(28, 7, 1.4),
  'toe': _Sheet(28, 7, 1.3),
  'sit': _Sheet(28, 7, 1.3),
  'tree': _Sheet(28, 7, 1.1),
  'lean': _Sheet(28, 7, 1.25),
};

class MovingFigure extends StatefulWidget {
  const MovingFigure(
    this.id, {
    super.key,
    required this.sex,
    this.zoom = 1,
    this.playing = true,
  });

  final String id;
  final Sex sex;
  final double zoom;
  final bool playing;

  @override
  State<MovingFigure> createState() => _MovingFigureState();
}

class _MovingFigureState extends State<MovingFigure>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier(0);
  double _seconds = 0;
  Duration _last = Duration.zero;
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_loaded, onError: (_, _) {});
  ImageInfo? _image;
  bool _still = false; // الشخص عطّل الحركة في إعدادات هاتفه

  void _tick(Duration t) {
    _seconds += (t - _last).inMicroseconds / 1e6;
    _last = t;
    _frame.value = _sheets[widget.id]!.frameAt(_seconds);
  }

  void _loaded(ImageInfo info, bool _) {
    setState(() {
      _image?.dispose();
      _image = info;
    });
  }

  void _load() {
    _stream?.removeListener(_listener);
    _stream = AssetImage(
      '${_folder(widget.sex)}/${widget.id}.webp',
    ).resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  void _sync() {
    final run = widget.playing && !_still;
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_stream == null) _load();
    _sync();
  }

  @override
  void didUpdateWidget(MovingFigure old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.sex != widget.sex) {
      _image?.dispose();
      _image = null;
      _seconds = 0;
      _frame.value = 0;
      _load();
    }
    _sync();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _image?.dispose();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image?.image;
    return Semantics(
      image: true,
      label: exerciseById(widget.id).name,
      child: SizedBox.expand(
        child: image == null || _still
            ? FigureStill(widget.id, sex: widget.sex, zoom: widget.zoom)
            : RepaintBoundary(
                child: CustomPaint(
                  painter: _FramePainter(
                    image,
                    _sheets[widget.id]!,
                    _frame,
                    widget.zoom,
                  ),
                ),
              ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.image, this.sheet, this.frame, this.zoom)
    : super(repaint: frame);
  final ui.Image image;
  final _Sheet sheet;
  final ValueNotifier<int> frame;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = image.width / sheet.columns;
    final i = frame.value;
    final side = size.shortestSide * zoom;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
        i % sheet.columns * cell,
        i ~/ sheet.columns * cell,
        cell,
        cell,
      ).deflate(.5),
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: side,
        height: side,
      ),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.image != image || old.zoom != zoom || old.sheet != sheet;
}

/// خريطة العضلات: جسم محايد وفوقه طبقات تزيد شدتها مع عمل العضلة.
class MuscleBody extends StatelessWidget {
  const MuscleBody({
    super.key,
    required this.sex,
    required this.load,
    this.back = false,
  });

  final Sex sex;
  final List<double> load;
  final bool back;

  // العضلات الظاهرة من كل جهة، بترتيب muscleNames.
  static const _front = [0, 1, 2, 3, 6, 7];
  static const _back = [2, 3, 4, 5, 6, 7];

  static double _smooth(double a, double b, double x) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  Widget build(BuildContext context) {
    final base = '${_folder(sex)}/body_${back ? 'back' : 'front'}_';
    Widget layer(String name, double opacity) => Positioned.fill(
      child: Image.asset(
        '$base$name.webp',
        opacity: AlwaysStoppedAnimation(opacity),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      ),
    );
    return Semantics(
      image: true,
      label: 'خريطة العضلات من ${back ? 'الخلف' : 'الأمام'}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            layer('base', 1),
            for (final m in back ? _back : _front) ...[
              if (load[m] > .02) layer('lo$m', _smooth(0, .3, load[m])),
              if (load[m] > .5) layer('hi$m', _smooth(.45, 1, load[m])),
            ],
          ],
        ),
      ),
    );
  }
}

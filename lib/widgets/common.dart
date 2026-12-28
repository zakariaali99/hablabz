// عناصر صغيرة تتكرر في أكثر من شاشة.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum ButtonLook { main, amber, quiet, glass }

class BigButton extends StatelessWidget {
  const BigButton(
    this.label, {
    super.key,
    required this.onTap,
    this.look = ButtonLook.main,
  });

  final String label;
  final VoidCallback? onTap;
  final ButtonLook look;

  @override
  Widget build(BuildContext context) {
    final (back, front) = switch (look) {
      ButtonLook.main => (C.pine, Colors.white),
      ButtonLook.amber => (C.amber, C.onAmber),
      ButtonLook.quiet => (C.pale, C.ink),
      ButtonLook.glass => (const Color(0x1FFFFFFF), Colors.white),
    };
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: back,
          foregroundColor: front,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: fontName,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// سطح أبيض مستدير يقبل اللمس.
class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.radius = 20,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final double radius;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: selected ? C.teal : Colors.transparent, width: 2),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// اختيار واحد من عدة خيارات متجاورة.
class Segments<V> extends StatelessWidget {
  const Segments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.wideFirst = false,
  });

  final Map<V, String> options;
  final V value;
  final ValueChanged<V> onChanged;
  final bool wideFirst;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: C.pale,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        for (final (i, e) in options.entries.indexed)
          Expanded(
            flex: wideFirst && i == 0 ? 9 : 5,
            child: Semantics(
              selected: e.key == value,
              button: true,
              child: Material(
                color: e.key == value ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(e.key),
                  child: SizedBox(
                    height: 46,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          e.value,
                          style: TextStyle(
                            fontWeight: e.key == value ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// صف بعنوان وشرح وقيمة، تحته خط.
class LineRow extends StatelessWidget {
  const LineRow({
    super.key,
    this.icon,
    required this.title,
    this.body,
    this.below,
    this.trailing,
    this.onTap,
    this.divider = C.line,
    this.softColor = C.soft,
  });

  final IconData? icon;
  final String title;
  final String? body;
  final Widget? below;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color divider;
  final Color softColor;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: divider)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 24),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: T.bold),
                if (body != null)
                  Text(body!, style: T.small.copyWith(color: softColor)),
                ?below,
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    ),
  );
}

/// رقم وبجانبه كلمة «سعرة».
class KcalValue extends StatelessWidget {
  const KcalValue(this.value, {super.key, this.bold = false});
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: value,
      style: TextStyle(
        fontSize: bold ? 21 : 19,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      ),
      children: const [
        TextSpan(
          text: ' سعرة',
          style: TextStyle(
            fontSize: 13,
            color: C.soft,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

class ProgressLine extends StatelessWidget {
  const ProgressLine(this.value, {super.key});
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 4,
        color: C.teal,
        backgroundColor: C.line,
      ),
    ),
  );
}

/// زر أيقونة بمساحة لمس 48، مع وصف لقارئ الشاشة.
class IconTap extends StatelessWidget {
  const IconTap(
    this.icon,
    this.label, {
    super.key,
    required this.onTap,
    this.dot = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    color: IconTheme.of(context).color,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: Badge(
      isLabelVisible: dot,
      backgroundColor: C.amber,
      smallSize: 9,
      child: Icon(icon, size: 25),
    ),
  );
}

class BackTap extends StatelessWidget {
  const BackTap({super.key});

  @override
  Widget build(BuildContext context) => IconTap(
    Icons.arrow_back_ios_new_rounded,
    'رجوع',
    onTap: () => Navigator.maybePop(context),
  );
}

/// بطاقة رقم بمقبض، وزرّي زيادة ونقصان.
class ValueCard extends StatelessWidget {
  const ValueCard({
    super.key,
    required this.label,
    required this.text,
    this.unit = '',
    this.note,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final String label;
  final String text;
  final String unit;
  final String? note;
  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;

  void _set(double v) {
    final rounded = min + ((v - min) / step).round() * step;
    onChanged(rounded.clamp(min, max).toDouble());
  }

  Widget _nudge(String sign, String hint, double by) => Semantics(
    button: true,
    label: '$hint، $label',
    excludeSemantics: true,
    child: Material(
      color: C.pale,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _set(value + by),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(sign == '+' ? Icons.add_rounded : Icons.remove_rounded),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            if (note != null)
              Text(note!, style: T.soft)
            else ...[
              _nudge('-', 'أقل', -step),
              const SizedBox(width: 6),
              _nudge('+', 'أكثر', step),
            ],
          ],
        ),
        Text.rich(
          TextSpan(
            text: text,
            style: T.number(44),
            children: [
              if (unit.isNotEmpty)
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 16,
                    letterSpacing: 0,
                    color: C.soft,
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: label,
          child: Slider(
            padding: EdgeInsets.zero,
            value: value.clamp(min, max),
            min: min,
            max: max,
            semanticFormatterCallback: (_) => '$text $unit',
            onChanged: _set,
          ),
        ),
      ],
    ),
  );
}

/// نافذة سفلية بشكل موحّد.
Future<R?> openSheet<R>(BuildContext context, Widget child) =>
    showModalBottomSheet<R>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: C.bg,
      barrierColor: const Color(0xBF06201D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: child,
        ),
      ),
    );

/// محتوى يمرّر، وتحته زر ثابت دائمًا في مكانه.
class PageWithButton extends StatelessWidget {
  const PageWithButton({
    super.key,
    required this.children,
    required this.button,
  });
  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          children: children,
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 20), child: button),
    ],
  );
}

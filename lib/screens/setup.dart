// إدخال البيانات في أربع خطوات. الشاشة نفسها تُستعمل لتعديلها لاحقًا من «بياناتي».
import 'package:material_ui/material_ui.dart';

import '../logic/text.dart';
import '../models/profile.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'ready.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.step, this.editing = false});
  final int step;
  final bool editing;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  // نعدّل نسخة، ولا يتغير شيء محفوظ قبل الضغط على الزر.
  late Profile draft = StoreScope.read(context).profile;

  void _set(Profile p) => setState(() => draft = p);

  void _next() {
    final store = StoreScope.read(context);
    final newWeight = draft.weight != store.profile.weight;
    store.setProfile(draft);
    if (widget.editing) {
      if (newWeight) store.logWeight(draft.weight);
      Navigator.pop(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => widget.step == 3
            ? const ReadyScreen()
            : SetupScreen(step: widget.step + 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                const BackTap(),
                const SizedBox(width: 8),
                Expanded(
                  child: widget.editing
                      ? const SizedBox()
                      : _Steps(widget.step),
                ),
                const SizedBox(width: 56),
              ],
            ),
          ),
          Expanded(
            child: PageWithButton(
              button: BigButton(
                widget.editing
                    ? 'احفظ'
                    : widget.step == 3
                    ? 'احسب خطتي'
                    : 'التالي',
                onTap: _next,
              ),
              children: [
                const SizedBox(height: 14),
                ...switch (widget.step) {
                  0 => _body(),
                  1 => _size(),
                  2 => _hours(),
                  _ => _goals(),
                },
              ],
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _body() => [
    const Text('عرّفنا على جسمك', style: T.h1),
    const SizedBox(height: 16),
    Row(
      children: [
        for (final (i, s) in Sex.values.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              selected: draft.sex == s,
              button: true,
              child: Tile(
                radius: 22,
                selected: draft.sex == s,
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
                onTap: () => _set(draft.copyWith(sex: s)),
                child: Column(
                  children: [
                    SizedBox(height: 180, child: FigureStill('walk', sex: s)),
                    Text(
                      s == Sex.male ? 'ذكر' : 'أنثى',
                      style: T.bold.copyWith(fontSize: 17),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    ),
    ValueCard(
      label: 'العمر',
      text: '${draft.age}',
      unit: 'سنة',
      value: draft.age.toDouble(),
      min: Profile.ageMin.toDouble(),
      max: Profile.ageMax.toDouble(),
      step: 1,
      onChanged: (v) => _set(draft.copyWith(age: v.round())),
    ),
    const _Hint('يختلف حرق الجسم في الراحة حسب الجنس والعمر.'),
  ];

  List<Widget> _size() => [
    const Text('الطول والوزن', style: T.h1),
    ValueCard(
      label: 'الطول',
      text: '${draft.height}',
      unit: 'سم',
      value: draft.height.toDouble(),
      min: Profile.heightMin.toDouble(),
      max: Profile.heightMax.toDouble(),
      step: 1,
      onChanged: (v) => _set(draft.copyWith(height: v.round())),
    ),
    WeightCard(
      value: draft.weight,
      onChanged: (v) => _set(draft.copyWith(weight: v)),
    ),
    const _Hint('تبقى بياناتك على هذا الجهاز فقط.'),
  ];

  List<Widget> _hours() => [
    const Text('متى يبدأ يومك وينتهي؟', style: T.h1),
    ValueCard(
      label: 'أستيقظ',
      text: clockText(draft.wake),
      value: draft.wake.toDouble(),
      min: Profile.wakeMin.toDouble(),
      max: Profile.wakeMax.toDouble(),
      step: 15,
      onChanged: (v) => _set(draft.copyWith(wake: v.round())),
    ),
    ValueCard(
      label: 'أنام',
      text: clockText(draft.sleep),
      value: draft.sleep.toDouble(),
      min: Profile.sleepMin.toDouble(),
      max: Profile.sleepMax.toDouble(),
      step: 15,
      onChanged: (v) => _set(draft.copyWith(sleep: v.round())),
    ),
    const _Hint(
      'نوزّع الحركة على ساعات يومك، ولا نقترح تمرينًا قويًا قرب نومك.',
    ),
  ];

  List<Widget> _goals() => [
    const Text('ما هدفك الآن؟', style: T.h1),
    for (final g in Goal.values)
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: _goal(g, g != Goal.lose || draft.canLose),
      ),
  ];

  Widget _goal(Goal g, bool allowed) => Semantics(
    selected: draft.goal == g,
    button: true,
    enabled: allowed,
    child: Opacity(
      opacity: allowed ? 1 : .6,
      child: Tile(
        radius: 18,
        selected: draft.goal == g,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        onTap: allowed ? () => _set(draft.copyWith(goal: g)) : null,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.title, style: T.bold.copyWith(fontSize: 17)),
              Text(
                allowed ? g.about : 'وزنك أقل من المعدل، فلا ننصح بهذا الهدف.',
                style: T.soft,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// بطاقة الوزن، مشتركة مع نافذة تسجيل الوزن.
class WeightCard extends StatelessWidget {
  const WeightCard({super.key, required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => ValueCard(
    label: 'الوزن',
    text: trimNumber(value),
    unit: 'كغم',
    value: value,
    min: Profile.weightMin,
    max: Profile.weightMax,
    step: .5,
    onChanged: onChanged,
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Text(text, style: T.small),
  );
}

class _Steps extends StatelessWidget {
  const _Steps(this.step);
  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'الخطوة ${step + 1} من 4',
    child: Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i <= step ? C.teal : C.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    ),
  );
}

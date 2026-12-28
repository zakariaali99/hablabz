// إحصائيات التقدم: الحرق، والخطوات، والعضلات، والوزن.
import 'package:material_ui/material_ui.dart';

import '../logic/coach.dart';
import '../logic/day_clock.dart';
import '../logic/text.dart';
import '../models/day.dart';
import '../models/exercise.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'setup.dart';
import 'today.dart';

enum _Tab {
  burn('الحرق'),
  steps('الخطوات'),
  muscles('العضلات'),
  weight('الوزن');

  const _Tab(this.label);
  final String label;
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  _Tab tab = _Tab.burn;
  bool back = false;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
        children: [
          const Text('التقدم', style: T.h1),
          const SizedBox(height: 14),
          Segments(
            options: {for (final t in _Tab.values) t: t.label},
            value: tab,
            onChanged: (t) => setState(() => tab = t),
          ),
          const SizedBox(height: 14),
          ...switch (tab) {
            _Tab.burn => _week(store, burn: true),
            _Tab.steps => _week(store, burn: false),
            _Tab.muscles => _muscles(store),
            _Tab.weight => _weight(store),
          },
        ],
      ),
    );
  }

  List<Widget> _title(String title, String body) => [
    Text(title, style: T.h2.copyWith(fontSize: 20)),
    Text(body, style: const TextStyle(color: C.soft)),
    const SizedBox(height: 16),
  ];

  List<Widget> _week(AppStore store, {required bool burn}) {
    final coach = store.coach, today = store.todayIndex;
    final week = [...store.week]..[today] = coach.day;
    double? value(int i) {
      final d = week[i];
      if (d == null) return null;
      if (!burn) return d.steps.toDouble();
      return i == today ? coach.burn : d.burn;
    }

    int? goal(int i) {
      if (i == today) return burn ? coach.target : coach.stepGoal;
      final d = week[i];
      return burn ? d?.target : d?.stepGoal;
    }

    final values = [for (var i = 0; i < 7; i++) value(i)];
    final goals = [for (var i = 0; i < 7; i++) goal(i)];
    final days = [
      for (var i = 0; i < 7; i++)
        if (values[i] != null) i,
    ];
    final met = days.where((i) => values[i]! >= goals[i]!).length;
    final missing = goals[today]! - values[today]!;
    final average = days.fold(0.0, (a, i) => a + values[i]!) / days.length;
    final unit = burn ? kcalText : stepsText;

    return [
      ..._title(
        !burn
            ? 'متوسطك ${stepsText(average)} في اليوم'
            : met == 0
            ? 'هدف الأسبوع في انتظارك'
            : 'بلغت هدفك في ${met == 1
                  ? 'يوم واحد'
                  : met == 2
                  ? 'يومين'
                  : daysText(met)} من ${days.length}',
        missing > 0
            ? 'اليوم ينقصك ${unit(missing.ceil())}.'
            : 'واليوم اكتمل هدفك.',
      ),
      WeekBars(
        values: values,
        goals: goals,
        today: today,
        label: burn ? 'سعرات الحركة' : 'الخطوات',
        format: (v) => burn ? grouped(v) : (v / 1000).toStringAsFixed(1),
      ),
      if (!burn)
        Text(
          'الأرقام فوق الأعمدة بالآلاف.',
          style: T.small.copyWith(fontSize: 13.5),
        ),
      const SizedBox(height: 22),
      const Text('ملاحظات الأسبوع', style: T.h2),
      ..._notes(values, goals, days, today, unit),
    ];
  }

  /// ملاحظات من الأيام المنتهية فقط، لأن اليوم لم يكتمل.
  List<Widget> _notes(
    List<double?> values,
    List<int?> goals,
    List<int> days,
    int today,
    String Function(num) unit,
  ) {
    final past = days.where((i) => i != today).toList()
      ..sort((a, b) => values[b]!.compareTo(values[a]!));
    if (past.length < 2) {
      return const [
        LineRow(
          title: 'سجلك في بدايته',
          body: 'تظهر الملاحظات بعد يومين كاملين من هذا الأسبوع.',
        ),
      ];
    }
    final best = past.first, calm = past.last;
    return [
      LineRow(
        title: 'أفضل أيامك ${weekDays[best]}',
        body:
            '${unit(values[best]!)}${values[best]! >= goals[best]! ? '، فوق هدفك' : ''}.',
      ),
      LineRow(
        title: '${weekDays[calm]} كان أهدأ',
        body: '${unit(values[calm]!)}. مشي عشر دقائق بعد الغداء يرفعه.',
      ),
    ];
  }

  List<Widget> _muscles(AppStore store) {
    final load = muscleLoad(store.week.whereType<DayRecord>());
    final worked = load.any((v) => v > .02);
    var least = 0;
    for (var i = 1; i < load.length; i++) {
      if (load[i] < load[least]) least = i;
    }
    final top = topMuscles(load);
    final advice = exercises
        .where((e) => e.kind != Kind.flex)
        .reduce((a, b) => b.muscles[least] > a.muscles[least] ? b : a);
    return [
      ..._title(
        worked
            ? '${muscleNames[least]} الأقل عملًا هذا الأسبوع'
            : 'لم تتمرن هذا الأسبوع بعد',
        !worked
            ? 'تتلوّن العضلات هنا بعد أول تمرين.'
            : top.isEmpty
            ? 'ما زال الأسبوع في بدايته.'
            : 'والأكثر عملًا: ${top.join('، ')}.',
      ),
      Container(
        height: 330,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: stageGlow,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Stack(
          children: [
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: MuscleBody(
                  key: ValueKey(back),
                  sex: store.profile.sex,
                  load: load,
                  back: back,
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: Tile(
                radius: 13,
                color: const Color(0x29FFFFFF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                onTap: () => setState(() => back = !back),
                child: const Text(
                  'الجهة الأخرى',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          const Text('لم يعمل', style: T.small),
          Expanded(
            child: Container(
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    Color(0xFFB9CBC4),
                    Color(0xFFE9B25A),
                    Color(0xFFE0662A),
                  ],
                ),
              ),
            ),
          ),
          const Text('عمل كثيرًا', style: T.small),
        ],
      ),
      const SizedBox(height: 6),
      const Text('توزيع العضلات تقديري.', style: T.small),
      const SizedBox(height: 14),
      BigButton(
        'جرّب تمرين ${advice.name.replaceFirst('تمرين ', '')}',
        onTap: () => openExercise(context, advice.id),
      ),
    ];
  }

  List<Widget> _weight(AppStore store) {
    final all = store.weights;
    final shown = all.length > 6 ? all.sublist(all.length - 6) : all;
    final values = [for (final w in shown) w.kg];
    final now = store.moment.date;
    int ago(WeightEntry w) => now.difference(dateOfKey(w.day)).inDays;
    String when(WeightEntry w) => switch (ago(w)) {
      <= 0 => 'اليوم',
      1 => 'أمس',
      2 => 'قبل يومين',
      final n => 'قبل ${daysText(n)}',
    };
    final change = values.length < 2 ? 0.0 : values.last - values.first;
    return [
      ..._title(
        values.length < 2
            ? 'سجّل وزنك مرة كل أسبوع'
            : change.abs() < .1
            ? 'وزنك ثابت'
            : '${change < 0 ? 'نزل' : 'زاد'} وزنك ${trimNumber(change.abs())} كغم',
        values.length < 2
            ? 'يظهر الاتجاه هنا بعد القراءة الثانية.'
            : 'التغير بين يوم وآخر طبيعي، والمهم هو الاتجاه.',
      ),
      if (values.length > 1) ...[
        WeightLine(values: values, from: when(shown.first)),
        const SizedBox(height: 14),
      ],
      BigButton(
        'سجّل وزنك اليوم',
        onTap: () => openSheet(context, _WeightSheet(store.profile.weight)),
      ),
      const SizedBox(height: 14),
      for (final w in shown.reversed)
        LineRow(
          title: '${trimNumber(w.kg)} كغم',
          body: when(w),
          trailing: all.length < 2
              ? null
              : IconTap(
                  Icons.delete_outline_rounded,
                  'احذف وزن ${when(w)}',
                  onTap: () => store.deleteWeight(w.id),
                ),
        ),
    ];
  }
}

class _WeightSheet extends StatefulWidget {
  const _WeightSheet(this.start);
  final double start;

  @override
  State<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends State<_WeightSheet> {
  late double kg = widget.start;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('وزنك اليوم', style: T.h1),
      WeightCard(value: kg, onChanged: (v) => setState(() => kg = v)),
      const SizedBox(height: 16),
      BigButton(
        'احفظ الوزن',
        onTap: () {
          StoreScope.read(context).logWeight(kg);
          Navigator.pop(context);
        },
      ),
    ],
  );
}

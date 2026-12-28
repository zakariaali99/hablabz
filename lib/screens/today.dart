// «يومي»: ملخص النشاط اليومي، وهو قلب التطبيق.
import 'package:material_ui/material_ui.dart';

import '../logic/burn.dart';
import '../logic/coach.dart';
import '../logic/text.dart';
import '../models/day.dart';
import '../models/exercise.dart';
import '../services/device.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'exercise_info.dart';
import 'profile.dart';
import 'today_sheets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final coach = store.coach;
    final judgement = coach.judge();
    final early = judgement.verdict == Verdict.early;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Hero(store: store, coach: coach, alert: judgement.needsAction),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صباحًا نسأل عن حالة الجسم أولًا، لأنها تغيّر هدف اليوم.
              if (early) _MoodPicker(coach: coach),
              _Verdict(judgement: judgement),
              if (!early && judgement.verdict != Verdict.paused)
                _MoodPicker(coach: coach),
              _Sources(store: store, coach: coach),
              const SizedBox(height: 20),
              const Text('إيقاع يومك', style: T.h2),
              const SizedBox(height: 8),
              _Rhythm(
                items: coach.rhythm(store.plan[store.todayIndex]),
                now: coach.now,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// تغمق الخلفية كلما اقترب المساء.
List<Color> _sky(double part) => part < .3
    ? const [Color(0xFF2F7F73), Color(0xFF17564E)]
    : part < .65
    ? const [Color(0xFF23695F), Color(0xFF114740)]
    : part < .82
    ? const [Color(0xFF1C5850), Color(0xFF0E3B36)]
    : const [Color(0xFF14463F), Color(0xFF092A27)];

class _Hero extends StatelessWidget {
  const _Hero({required this.store, required this.coach, required this.alert});
  final AppStore store;
  final Coach coach;
  final bool alert;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _sky(coach.dayPart(coach.now)),
      ),
    ),
    child: SafeArea(
      bottom: false,
      child: IconTheme.merge(
        data: const IconThemeData(color: Colors.white),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'حبلبز',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconTap(
                          Icons.notifications_none_rounded,
                          'التنبيهات',
                          dot: alert,
                          onTap: () => openSheet(context, const NotesSheet()),
                        ),
                        IconTap(
                          Icons.person_outline_rounded,
                          'بياناتي',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${weekDays[store.todayIndex]}، ${clockText(coach.now)}',
                      style: const TextStyle(color: C.onDark),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder(
                      tween: Tween(begin: 0.0, end: coach.burn),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) =>
                          Text(grouped(v), style: T.number(76)),
                    ),
                    Text(
                      'سعرة حرقتها بالحركة، من ${coach.target}',
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFFC9DBD5),
                      ),
                    ),
                  ],
                ),
              ),
              DayCurve(coach),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.judgement});
  final Judgement judgement;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.read(context);
    void ways() => openSheet(context, const WaysSheet());
    final button = switch (judgement.verdict) {
      Verdict.paused => BigButton(
        'استأنف الخطة',
        onTap: () => store.setPaused(false),
      ),
      Verdict.reached || Verdict.bedtime => BigButton(
        'تمدد خفيف',
        look: ButtonLook.quiet,
        onTap: () => openExercise(context, 'sit'),
      ),
      Verdict.low => BigButton(
        'أكمل حرق اليوم',
        look: ButtonLook.amber,
        onTap: ways,
      ),
      Verdict.behind => BigButton(
        'عوّض الآن',
        look: ButtonLook.amber,
        onTap: ways,
      ),
      _ => BigButton('اختر تمرينًا', onTap: ways),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 22),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judgement.title, style: T.h2.copyWith(fontSize: 20)),
            Text(judgement.body, style: const TextStyle(color: C.soft)),
            const SizedBox(height: 14),
            button,
          ],
        ),
      ),
    );
  }
}

class _MoodPicker extends StatelessWidget {
  const _MoodPicker({required this.coach});
  final Coach coach;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('كيف جسمك اليوم؟', style: T.h2),
        const SizedBox(height: 10),
        Segments(
          options: {for (final m in Mood.values) m: m.label},
          value: coach.day.mood,
          onChanged: StoreScope.read(context).setMood,
        ),
        const SizedBox(height: 8),
        Text(switch (coach.day.mood) {
          Mood.low =>
            'خفّفنا هدف اليوم إلى ${kcalText(coach.target)}، والاقتراحات أهدأ.',
          Mood.up => 'رفعنا هدف اليوم قليلًا إلى ${kcalText(coach.target)}.',
          Mood.ok => 'إن كنت متعبًا نخفف هدف اليوم.',
        }, style: T.small),
      ],
    ),
  );
}

class _Sources extends StatelessWidget {
  const _Sources({required this.store, required this.coach});
  final AppStore store;
  final Coach coach;

  @override
  Widget build(BuildContext context) {
    final day = coach.day;
    final minutes = day.exerciseMinutes;
    final sensorOff = store.sensor != SensorState.on;
    // نقرّب الحركة والراحة أولًا حتى يساوي المجموع ما يراه الشخص.
    final rest = coach.restKcal.round(), move = coach.burn.round();
    final exercise = coach.exerciseKcal.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('من أين جاء حرقك', style: T.h2),
        LineRow(
          icon: Icons.directions_walk_rounded,
          title: stepsText(day.steps),
          body: sensorOff ? 'العدّاد التلقائي متوقف. اضغط للتفاصيل.' : null,
          below: ProgressLine(day.steps / coach.stepGoal),
          trailing: KcalValue(grouped(move - exercise)),
          onTap: () => openSheet(context, const StepsSheet()),
        ),
        LineRow(
          icon: Icons.fitness_center_rounded,
          title: day.sessions.isEmpty
              ? 'لا تمارين بعد'
              : '${minutesText(minutes < 1 ? 1 : minutes)} تمرين',
          below: ProgressLine(minutes / dayMinutes(coach.profile, day.mood)),
          trailing: KcalValue('$exercise'),
          onTap: () => day.sessions.isEmpty
              ? store.openTab(1)
              : openSheet(context, const SessionsSheet()),
        ),
        LineRow(
          icon: Icons.favorite_border_rounded,
          title: 'جسمك في الراحة',
          body: 'منذ منتصف الليل',
          trailing: KcalValue(grouped(rest)),
        ),
        LineRow(
          title: 'مجموع حرق اليوم',
          divider: Colors.transparent,
          trailing: KcalValue(grouped(rest + move), bold: true),
        ),
      ],
    );
  }
}

class _Rhythm extends StatelessWidget {
  const _Rhythm({required this.items, required this.now});
  final List<RhythmItem> items;
  final int now;

  void _open(BuildContext context, String action) {
    final store = StoreScope.read(context);
    switch (action) {
      case 'plan':
        store.openTab(2);
      case 'ways':
        openSheet(context, const WaysSheet());
      default:
        openExercise(context, action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final open = items.where((i) => !i.done);
    final next =
        open.where((i) => i.at <= now).lastOrNull ??
        open.where((i) => i.at > now).firstOrNull;
    return Column(
      children: [
        for (final i in items)
          InkWell(
            onTap: () => _open(context, i.action),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 74,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(clockText(i.at), style: T.small),
                    ),
                  ),
                  _Dot(done: i.done, now: i == next, last: i == items.last),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(i.title, style: T.bold),
                          Text(i.body, style: T.small),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.done, required this.now, required this.last});
  final bool done;
  final bool now;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? C.teal
        : now
        ? C.amber
        : null;
    return SizedBox(
      width: 24,
      child: Column(
        children: [
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.only(top: 6, bottom: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(
                color: color ?? const Color(0xFFB7C8C1),
                width: 2,
              ),
              boxShadow: [
                if (now && !done)
                  const BoxShadow(color: Color(0x33E9A23B), spreadRadius: 5),
              ],
            ),
          ),
          if (!last)
            const Expanded(
              child: VerticalDivider(width: 2, thickness: 2, color: C.line),
            ),
        ],
      ),
    );
  }
}

/// يفتح شرح تمرين من أي شاشة.
void openExercise(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ExerciseInfoScreen(exercise: exerciseById(id)),
  ),
);

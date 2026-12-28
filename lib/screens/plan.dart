// جدول الأسبوع: نوع التمرين ومدته ووقته لكل يوم.
import 'package:material_ui/material_ui.dart';

import '../logic/session_plan.dart';
import '../logic/text.dart';
import '../models/exercise.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'today_sheets.dart';
import 'workout.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final today = store.todayIndex, i = _picked ?? today;
    final p = store.plan[i], profile = store.profile, week = store.week;
    final trainDays = store.plan.where((d) => d.kind != Kind.rest).length;
    final total = store.plan.fold(0, (a, d) => a + d.minutes);
    final rest = p.kind == Kind.rest;
    final session = rest
        ? const <Round>[]
        : mixedSession(kindSets[p.kind]!, p.minutes);
    final doneMinutes = week[i]?.exerciseMinutes ?? 0;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
        children: [
          const Text('جدول الأسبوع', style: T.h1),
          Text(
            trainDays == 0
                ? 'لا أيام تمرين هذا الأسبوع.'
                : '${daysText(trainDays)}، ${minutesText(total)} تمرين في الأسبوع.',
            style: const TextStyle(color: C.soft),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var k = 0; k < 7; k++)
                Expanded(
                  child: Semantics(
                    selected: k == i,
                    button: true,
                    label: '${weekDays[k]}، ${store.plan[k].kind.label}',
                    excludeSemantics: true,
                    child: Tile(
                      radius: 16,
                      color: k == i ? Colors.white : Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      onTap: () => setState(() => _picked = k),
                      child: Column(
                        children: [
                          DayRing(
                            minutes: store.plan[k].minutes,
                            done: store.plan[k].minutes == 0
                                ? 0
                                : (week[k]?.exerciseMinutes ?? 0) /
                                      store.plan[k].minutes,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            child: Text(
                              ' ${shortDay(k)} ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: k == i ? FontWeight.w600 : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${weekDays[i]}${i == today ? ' (اليوم)' : ''}',
                  style: T.h2,
                ),
              ),
              if (doneMinutes >= 1)
                Text('أنجزت ${minutesText(doneMinutes)}', style: T.small),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (n, k) in Kind.values.indexed) ...[
                if (n > 0) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    selected: k == p.kind,
                    button: true,
                    child: Tile(
                      radius: 16,
                      selected: k == p.kind,
                      padding: const EdgeInsets.fromLTRB(2, 4, 2, 7),
                      onTap: () => store.setPlanDay(
                        i,
                        p.copyWith(
                          kind: k,
                          minutes: k == Kind.rest
                              ? 0
                              : p.minutes == 0
                              ? 15
                              : p.minutes,
                        ),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 56,
                            child: k == Kind.rest
                                ? const Icon(
                                    Icons.nightlight_outlined,
                                    color: C.teal,
                                    size: 28,
                                  )
                                : FigureStill(k.figure, sex: profile.sex),
                          ),
                          FittedBox(
                            child: Text(
                              k.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: k == p.kind
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (rest)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'الراحة جزء من الخطة، وتبقى خطواتك محسوبة.',
                style: TextStyle(color: C.soft),
              ),
            )
          else ...[
            ValueCard(
              label: 'المدة',
              text: '${p.minutes}',
              unit: 'دقيقة',
              note: 'نحو ${kcalText(sessionBurn(profile, session))}',
              value: p.minutes.toDouble(),
              min: 5,
              max: 60,
              step: 5,
              onChanged: (v) =>
                  store.setPlanDay(i, p.copyWith(minutes: v.round())),
            ),
            const SizedBox(height: 14),
            Segments(
              options: const {true: 'صباحًا', false: 'مساءً'},
              value: p.morning,
              onChanged: (v) => store.setPlanDay(i, p.copyWith(morning: v)),
            ),
            if (i == today) ...[
              const SizedBox(height: 14),
              BigButton(
                'ابدأ تمرين اليوم',
                onTap: () => startWorkout(
                  context,
                  session,
                  sessionName(session.map((s) => s.exercise)),
                ),
              ),
            ],
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: C.line),
          SwitchRow(
            title: 'إيقاف الخطة مؤقتًا',
            body: 'للسفر أو المرض، بلا تنبيهات.',
            value: store.paused,
            onChanged: store.setPaused,
          ),
        ],
      ),
    );
  }
}

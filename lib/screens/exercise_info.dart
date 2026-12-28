// شرح التمرين: الحركة، والمدة، والخطوات، والعضلات.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/session_plan.dart';
import '../logic/text.dart';
import '../models/exercise.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'workout.dart';

class ExerciseInfoScreen extends StatelessWidget {
  const ExerciseInfoScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final p = StoreScope.of(context).profile;
    final e = exercise, q = singleSession(e), minutes = sessionMinutes(q);
    final stage = (MediaQuery.sizeOf(context).height * .42).clamp(240.0, 380.0);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    height: stage,
                    decoration: const BoxDecoration(gradient: stageGlow),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          top: 36,
                          child: MovingFigure(e.id, sex: p.sex),
                        ),
                        const SafeArea(
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: IconTheme(
                              data: IconThemeData(color: Colors.white),
                              child: BackTap(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.name, style: T.h1),
                        Text(
                          '${e.kind.label}${e.calm ? '، مناسب لليل' : ''}',
                          style: const TextStyle(color: C.soft),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _fact('$minutes', minutesWord(minutes)),
                            _fact(
                              '${e.rounds}',
                              e.rounds == 1 ? 'جولة' : 'جولات',
                              line: true,
                            ),
                            _fact(
                              '${sessionBurn(p, q).round()}',
                              'سعرة لك',
                              line: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text('طريقة الأداء', style: T.h2),
                        for (final (i, s) in e.steps.indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: C.teal,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(child: Text(s)),
                              ],
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 24),
                          padding: const EdgeInsetsDirectional.only(start: 14),
                          decoration: const BoxDecoration(
                            border: BorderDirectional(
                              start: BorderSide(color: C.amber, width: 3),
                            ),
                          ),
                          child: Text(e.tip),
                        ),
                        const Text('أين تشعر بالتمرين', style: T.h2),
                        Container(
                          height: 226,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            gradient: stageGlow,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              for (final back in [false, true])
                                Expanded(
                                  child: OverflowBox(
                                    maxWidth: 226,
                                    maxHeight: 226,
                                    child: MuscleBody(
                                      sex: p.sex,
                                      load: e.muscles,
                                      back: back,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text('${topMuscles(e.muscles).join('، ')}.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                child: BigButton(
                  'ابدأ التمرين',
                  onTap: () => startWorkout(context, q, e.name),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fact(String value, String label, {bool line = false}) => Expanded(
    child: Container(
      padding: EdgeInsetsDirectional.only(start: line ? 14 : 0),
      decoration: line
          ? const BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: C.line)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: T.number(30)),
          Text(label, style: T.small),
        ],
      ),
    ),
  );
}

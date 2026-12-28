// قائمة التمارين وتصنيفاتها.
import 'package:material_ui/material_ui.dart';

import '../logic/session_plan.dart';
import '../logic/text.dart';
import '../models/exercise.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'today.dart';

enum _Filter {
  all('الكل'),
  calm('ليلية هادئة'),
  cardio('حرق'),
  strength('قوة'),
  flex('مرونة'),
  balance('توازن');

  const _Filter(this.label);
  final String label;

  bool matches(Exercise e) => switch (this) {
    all => true,
    calm => e.calm && e.id != 'walk',
    _ => e.kind.name == name,
  };
}

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  _Filter filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final p = StoreScope.of(context).profile;
    final list = exercises.where(filter.matches).toList();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 18, bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('التمارين', style: T.h1),
                Text(
                  'الحرق محسوب لوزنك، ${trimNumber(p.weight)} كغم.',
                  style: const TextStyle(color: C.soft),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
            child: Row(
              children: [
                for (final f in _Filter.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Semantics(
                      selected: f == filter,
                      button: true,
                      child: Tile(
                        radius: 13,
                        color: f == filter ? C.pine : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 10,
                        ),
                        onTap: () => setState(() => filter = f),
                        child: Text(
                          f.label,
                          style: TextStyle(
                            color: f == filter ? Colors.white : C.ink,
                            fontWeight: f == filter ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 158 + 58 * scale,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final e = list[i], q = singleSession(e);
              return Tile(
                radius: 22,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                onTap: () => openExercise(context, e.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: FigureStill(e.id, sex: p.sex, zoom: 1.08),
                    ),
                    const Spacer(),
                    FittedBox(child: Text(e.name, style: T.bold)),
                    FittedBox(
                      child: Text(
                        '${minutesText(sessionMinutes(q))}، ${kcalText(sessionBurn(p, q))}',
                        style: T.small,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

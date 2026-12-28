// يفتح كل شاشة على هاتف صغير وآخر كبير، وبخط مكبّر. أي نص خارج مكانه يُسقط الاختبار.
// لحفظ الصور: SHOTS=1 flutter test test/screens_test.dart --update-goldens
import 'package:flutter_test/flutter_test.dart';
import 'package:hablabz/main.dart';
import 'package:hablabz/models/exercise.dart';
import 'package:hablabz/models/profile.dart';
import 'package:hablabz/screens/exercise_info.dart';
import 'package:hablabz/screens/profile.dart';
import 'package:hablabz/screens/ready.dart';
import 'package:hablabz/screens/setup.dart';
import 'package:hablabz/screens/today_sheets.dart';
import 'package:hablabz/screens/workout.dart';
import 'package:hablabz/logic/session_plan.dart';
import 'package:hablabz/state/app_store.dart';
import 'package:hablabz/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

typedef Open = Future<void> Function(
  WidgetTester t,
  NavigatorState nav,
  AppStore s,
);

Open push(Widget Function(AppStore s) page) => (t, nav, s) async {
  nav.push(MaterialPageRoute<void>(builder: (_) => page(s)));
};
Open sheet(Widget w) => (t, nav, s) async {
  openSheet<void>(nav.context, w);
};
Open tab(int i, [String? tap, double drag = 0]) => (t, nav, s) async {
  s.openTab(i);
  await t.pump();
  if (tap != null) {
    await t.tap(find.text(tap).last);
    await t.pump();
  }
  if (drag > 0) {
    await t.drag(find.byType(Scrollable).first, Offset(0, -drag));
  }
};

final screens = <String, (int hour, Open? open)>{
  '01-welcome': (9, null),
  '02-sex-age': (9, push((_) => const SetupScreen(step: 0))),
  '03-height-weight': (9, push((_) => const SetupScreen(step: 1))),
  '04-hours': (9, push((_) => const SetupScreen(step: 2))),
  '05-goal': (9, push((_) => const SetupScreen(step: 3))),
  '06-ready': (9, push((_) => const ReadyScreen())),
  '07-morning': (8, tab(0)),
  '08-night': (21, tab(0)),
  '09-night-scrolled': (21, tab(0, null, 900)),
  '10-ways': (21, sheet(const WaysSheet())),
  '11-notes': (21, sheet(const NotesSheet())),
  '12-steps': (21, sheet(const StepsSheet())),
  '13-exercises': (21, tab(1)),
  '14-info': (
    21,
    push((_) => ExerciseInfoScreen(exercise: exerciseById('squat'))),
  ),
  '15-info-muscles': (
    21,
    (t, nav, s) async {
      await push((_) => ExerciseInfoScreen(exercise: exerciseById('squat')))(
        t,
        nav,
        s,
      );
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.drag(find.byType(ListView).last, const Offset(0, -900));
    },
  ),
  '16-workout': (
    21,
    (t, nav, s) async {
      await push(
        (_) => WorkoutScreen(
          session: mixedSession(calmSet, 20),
          name: 'جلسة هادئة',
        ),
      )(t, nav, s);
    },
  ),
  '17-done': (
    21,
    (t, nav, s) async {
      final done = s.addSession(name: 'مشي سريع', work: {'walk': 1680});
      await push((_) => DoneScreen(session: done))(t, nav, s);
    },
  ),
  '18-plan': (21, tab(2)),
  '19-burn': (21, tab(3)),
  '20-steps': (21, tab(3, 'الخطوات')),
  '21-muscles': (21, tab(3, 'العضلات')),
  '22-weight': (21, tab(3, 'الوزن')),
  '23-profile': (21, push((_) => const ProfileScreen())),
  '24-paused': (
    21,
    (t, nav, s) async {
      s.setPaused(true);
    },
  ),
  '25-sessions': (21, sheet(const SessionsSheet())),
};

const phones = {
  'small': (Size(320, 568), 1.0),
  'design': (Size(390, 844), 1.0),
  'large-text': (Size(360, 720), 1.3),
  'large': (Size(480, 1040), 1.0),
};

void main() {
  setUpAll(loadFonts);
  for (final phone in phones.entries) {
    group(phone.key, () {
      for (final s in screens.entries) {
        testWidgets(s.key, (t) async {
          usePhone(t, phone.value.$1);
          t.platformDispatcher.textScaleFactorTestValue = phone.value.$2;
          addTearDown(t.platformDispatcher.clearAllTestValues);
          final clock = FakeClock(tuesday(s.value.$1));
          final female = s.key.startsWith('21');
          final store = sampleStore(
            clock,
            profile: female
                ? testProfile.copyWith(sex: Sex.female)
                : testProfile,
          );
          if (s.value.$2 == null) store.started = false;
          await t.pumpWidget(HablabzApp(store: store));
          final nav = t.state<NavigatorState>(find.byType(Navigator).first);
          await s.value.$2?.call(t, nav, store);
          if (s.key == '16-workout') {
            await t.pump();
            clock.now = clock.now.add(const Duration(seconds: 260));
            await t.pump(const Duration(milliseconds: 200));
          }
          if (shooting) {
            await settle(t);
            await expectLater(
              find.byType(HablabzApp),
              matchesGoldenFile('../build/shots/${phone.key}/${s.key}.png'),
            );
          } else {
            await t.pump();
            await t.pump(const Duration(seconds: 1));
          }
          await t.pumpWidget(const SizedBox());
          store.dispose();
        });
      }
    });
  }
}

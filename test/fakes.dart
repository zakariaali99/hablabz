// بدائل عن الهاتف للاختبار: ساعة نتحكم فيها، وحساس وتنبيهات وهمية.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hablabz/models/day.dart';
import 'package:hablabz/logic/burn.dart';
import 'package:hablabz/models/profile.dart';
import 'package:hablabz/services/device.dart';
import 'package:hablabz/services/reminders.dart';
import 'package:hablabz/state/app_store.dart';
import 'package:hablabz/state/storage.dart';
import 'package:material_ui/material_ui.dart';

class FakeClock {
  FakeClock(this.now);
  DateTime now;
  DateTime call() => now;
}

class FakeDevice implements Device {
  FakeDevice([this.state = SensorState.on]);
  SensorState state;
  final totals = StreamController<int>.broadcast(sync: true);

  @override
  Future<SensorState> stepSensor({bool ask = false}) async => state;
  @override
  Stream<int> get stepTotals => totals.stream;
  @override
  Future<void> keepAwake(bool on) async {}
}

class FakeReminders implements Reminders {
  FakeReminders({this.allow = true});
  bool allow;
  List<Reminder> list = [];

  @override
  Future<bool> askPermission() async => allow;
  @override
  Future<void> replaceAll(List<Reminder> l) async => list = l;
}

const testProfile = Profile(weight: 78);

/// الثلاثاء 29 ديسمبر 2026، كما في التصميم.
DateTime tuesday(int hour, [int minute = 0]) =>
    DateTime(2026, 12, 29, hour, minute);

Session session(String id, String name, int at, Map<String, double> work) =>
    Session(
      id: id,
      name: name,
      at: at,
      work: work,
      kcal: workBurn(testProfile, work),
    );

/// متجر فيه أسبوع يشبه أرقام التصميم.
AppStore sampleStore(FakeClock clock, {Profile profile = testProfile}) {
  final store = AppStore(
    storage: MemoryStorage(),
    device: FakeDevice(),
    reminders: FakeReminders(),
    clock: clock.call,
  );
  store
    ..profile = profile
    ..started = true
    ..remindersOn = true
    ..sensor = SensorState.on
    ..weights = const [
      WeightEntry(id: 'w1', day: '2026-12-01', kg: 78.8),
      WeightEntry(id: 'w2', day: '2026-12-08', kg: 78.3),
      WeightEntry(id: 'w3', day: '2026-12-18', kg: 78.5),
      WeightEntry(id: 'w4', day: '2026-12-28', kg: 78),
    ];
  DayRecord past(String key, int steps, double burn, List<Session> s) =>
      DayRecord(
        key: key,
        samples: [StepSample(1410, steps)],
        sessions: s,
        burn: burn,
        target: 338,
        stepGoal: 8000,
      );
  final minute = clock.now.hour * 60 + clock.now.minute;
  final all = const [
    StepSample(480, 700),
    StepSample(780, 1900),
    StepSample(900, 3000),
    StepSample(1080, 4300),
    StepSample(1250, 5620),
  ];
  store.days = {
    for (final d in [
      past('2026-12-26', 8480, 358, [
        session('a', 'جلسة منزلية', 1100, {'run': 650, 'rope': 600}),
      ]),
      past('2026-12-27', 6720, 284, [
        session('b', 'جلسة منزلية', 1100, {
          'squat': 350,
          'push': 350,
          'plank': 300,
        }),
      ]),
      past('2026-12-28', 8960, 379, [
        session('c', 'جلسة منزلية', 510, {'toe': 400, 'sit': 350}),
      ]),
      DayRecord(
        key: '2026-12-29',
        samples: [
          for (final s in all)
            if (s.at <= minute) s,
        ],
        sessions: [
          if (minute >= 460) session('d', 'الجري في المكان', 460, {'run': 600}),
        ],
      ),
    ])
      d.key: d,
  };
  return store;
}

/// الخط الحقيقي، وإلا رسم الاختبار مربعات بدل الحروف.
Future<void> loadFonts() async {
  final plex = FontLoader('PlexArabic');
  for (final w in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    plex.addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-$w.ttf'));
  }
  await plex.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

/// هاتف بمقاس محدد.
void usePhone(WidgetTester t, Size size) {
  t.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2
    ..padding = const FakeViewPadding(top: 56, bottom: 32)
    ..viewPadding = const FakeViewPadding(top: 56, bottom: 32);
  addTearDown(t.view.reset);
}

/// يمنح الصور وقتًا حقيقيًا للتحميل. لا نستعمل pumpAndSettle لأن المجسّم لا يتوقف.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 350));
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    });
  }
  await t.pump(const Duration(milliseconds: 350));
}

bool get shooting => Platform.environment['SHOTS'] != null;

// رحلة المستخدم كاملة، وحفظ البيانات، والحساس، والتنبيهات.
import 'package:flutter_test/flutter_test.dart';
import 'package:hablabz/logic/burn.dart';
import 'package:hablabz/logic/coach.dart';
import 'package:hablabz/main.dart';
import 'package:hablabz/models/day.dart';
import 'package:hablabz/models/exercise.dart';
import 'package:hablabz/models/profile.dart';
import 'package:hablabz/state/app_store.dart';
import 'package:hablabz/state/storage.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  setUpAll(loadFonts);

  late FakeClock clock;
  late MemoryStorage storage;
  late FakeDevice device;
  late FakeReminders reminders;

  AppStore make() => AppStore(
    storage: storage,
    device: device,
    reminders: reminders,
    clock: clock.call,
  );

  setUp(() {
    clock = FakeClock(tuesday(9));
    storage = MemoryStorage();
    device = FakeDevice();
    reminders = FakeReminders();
  });

  Future<void> tapText(WidgetTester t, String text) async {
    final f = find.text(text).last;
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
  }

  testWidgets('من أول فتح إلى إنهاء تمرين ثم إعادة الفتح', (t) async {
    usePhone(t, const Size(390, 844));
    var store = make();
    await store.load();
    await t.pumpWidget(HablabzApp(store: store));

    await tapText(t, 'ابدأ بإدخال بياناتك');
    await tapText(t, 'أنثى');
    await tapText(t, 'التالي');
    await t.tap(find.byIcon(Icons.add_rounded).first); // الطول
    await tapText(t, 'التالي');
    await tapText(t, 'التالي');
    await tapText(t, 'أرفع لياقتي');
    await tapText(t, 'احسب خطتي');
    expect(find.text('هذه خطتك اليومية'), findsOneWidget);
    await tapText(t, 'افتح يومي');
    await t.pump(const Duration(seconds: 1));

    expect(store.started, isTrue);
    expect(store.profile.sex, Sex.female);
    expect(store.profile.height, 176);
    expect(store.profile.goal, Goal.fit);
    expect(store.weights, hasLength(1));
    expect(store.remindersOn, isTrue);
    expect(store.coach.burn, 0, reason: 'السجل يبدأ فارغًا');

    // تمرين من القائمة حتى نهايته
    await tapText(t, 'التمارين');
    await tapText(t, 'مشي سريع');
    await tapText(t, 'ابدأ التمرين');
    clock.now = clock.now.add(const Duration(minutes: 11));
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(seconds: 1));
    final kcal = workBurn(store.profile, {'walk': 600});
    expect(find.text('أُضيف إلى يومك'), findsOneWidget);
    expect(store.coach.burn, closeTo(kcal, .01));
    await tapText(t, 'العودة إلى يومي');
    expect(find.text('10 دقائق تمرين'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    store.dispose();

    // إغلاق التطبيق وفتحه
    store = make();
    await store.load();
    await t.pumpWidget(HablabzApp(store: store));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('10 دقائق تمرين'), findsOneWidget);
    expect(store.coach.burn, closeTo(kcal, .01));
    expect(store.profile.height, 176);
    await t.pumpWidget(const SizedBox());
    store.dispose();
  });

  testWidgets('التوقف في منتصف التمرين يحفظ ما أُنجز', (t) async {
    usePhone(t, const Size(390, 844));
    final store = sampleStore(clock);
    await t.pumpWidget(HablabzApp(store: store));
    final before = store.today.sessions.length;
    await tapText(t, 'الجدول');
    await tapText(t, 'ابدأ تمرين اليوم');
    clock.now = clock.now.add(const Duration(seconds: 53));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.byTooltip('إنهاء'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    // المؤقت متوقف والسؤال ظاهر
    clock.now = clock.now.add(const Duration(minutes: 5));
    await t.pump(const Duration(milliseconds: 200));
    await tapText(t, 'احفظ وتوقف');
    await t.pump(const Duration(seconds: 1));
    expect(store.today.sessions.length, before + 1);
    expect(store.today.sessions.last.seconds, closeTo(50, .2));
    await t.pumpWidget(const SizedBox());
    store.dispose();
  });

  testWidgets('اقتراحات المساء تبدأ تمرينًا وتحترم الدقائق', (t) async {
    usePhone(t, const Size(390, 844));
    clock.now = tuesday(21);
    final store = sampleStore(clock);
    await t.pumpWidget(HablabzApp(store: store));
    await tapText(t, 'أكمل حرق اليوم');
    expect(find.text('ينقصك 120 سعرة'), findsOneWidget);
    await tapText(t, '10');
    expect(find.text('10'), findsWidgets);
    expect(find.text('25'), findsNothing);
    await tapText(t, 'مشي سريع');
    expect(find.text('استعد'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    store.dispose();
  });

  group('المتجر', () {
    Future<AppStore> open() async {
      final s = make();
      await s.load();
      s.profile = testProfile;
      s.finishSetup();
      await s.connectSensor();
      addTearDown(s.dispose);
      return s;
    }

    test('خطوات الحساس: أول قراءة بداية، ثم تُجمع حتى والتطبيق مغلق', () async {
      final s = await open();
      device.totals.add(50000);
      expect(s.today.steps, 0);
      clock.now = tuesday(10);
      device.totals.add(51000);
      expect(s.today.steps, 1000);
      clock.now = tuesday(13);
      device.totals.add(53000);
      expect(s.today.steps, 3000);
      // إعادة تشغيل الهاتف
      clock.now = tuesday(14);
      device.totals.add(200);
      expect(s.today.steps, 3200);
    });

    test('خطوات بين يومين تتوزع، وهدف الأمس لا يتغير', () async {
      clock.now = tuesday(22);
      final s = await open();
      s.setMood(Mood.low);
      device.totals.add(1000);
      final yesterday = s.moment.key;
      clock.now = tuesday(22).add(const Duration(hours: 10, minutes: 30));
      device.totals.add(2000);
      expect(s.days[yesterday]!.steps, 500);
      expect(s.today.steps, 500);
      expect(s.days[yesterday]!.target, 237);
      expect(s.coach.target, 338);
      final burn = s.days[yesterday]!.burn;
      expect(burn, closeTo(stepsBurn(testProfile, 500), .01));
      s.logWeight(90);
      expect(s.days[yesterday]!.burn, burn);
      expect(s.days[yesterday]!.target, 237);
    });

    test('الحذف بالمعرّف، والمعرّفات لا تتكرر', () async {
      final s = await open();
      for (var i = 0; i < 3; i++) {
        s.addManualSteps(500);
      }
      final ids = [for (final m in s.today.manual) m.id];
      expect(ids.toSet(), hasLength(3));
      s.deleteManualSteps(ids[1]);
      expect([for (final m in s.today.manual) m.id], [ids[0], ids[2]]);
      final a = s.addSession(name: 'أ', work: {'run': 600});
      expect(s.coach.burn, greaterThan(70));
      s.deleteSession(a.id);
      expect(s.today.sessions, isEmpty);
    });

    test('وزن واحد في اليوم', () async {
      final s = await open();
      final id = s.weights.single.id;
      s.logWeight(77.5);
      expect(s.weights.single.id, id);
      expect(s.weights.single.kg, 77.5);
      expect(s.profile.weight, 77.5);
    });

    test('كل البيانات تعود كما كانت', () async {
      final s = await open();
      s
        ..addManualSteps(1000)
        ..setPlanDay(0, const PlanDay(Kind.balance, 35, morning: true))
        ..setPaused(true)
        ..addSession(name: 'ب', work: {'squat': 90}, steps: 12);
      await Future<void>.delayed(Duration.zero);
      final b = make();
      await b.load();
      addTearDown(b.dispose);
      expect(b.today.toJson(), s.today.toJson());
      expect(b.plan.first.toJson(), s.plan.first.toJson());
      expect(b.paused, isTrue);
      expect(b.profile.toJson(), s.profile.toJson());
    });

    test('ثلاثة تنبيهات في اليوم على الأكثر، ولا شيء عند الإيقاف', () async {
      final s = await open();
      await s.setReminders(true);
      final list = s.buildReminders();
      final perDay = <int, int>{};
      for (final r in list) {
        expect(r.at.isAfter(clock.now), isTrue);
        perDay[r.at.day] = (perDay[r.at.day] ?? 0) + 1;
      }
      expect(perDay.values.every((n) => n <= 3), isTrue);
      expect(perDay[29], 2, reason: 'تنبيه الصباح فات');
      expect(list[1].title, 'حرق اليوم غير مكتمل');
      s.addManualSteps(12000);
      expect(s.buildReminders()[1].title, 'بلغت حرق اليوم');
      expect(s.coach.judge().verdict, Verdict.reached);
      s.setPaused(true);
      expect(s.buildReminders(), isEmpty);
    });

    test('رفض التنبيهات لا يفعّلها', () async {
      reminders.allow = false;
      final s = await open();
      expect(await s.setReminders(true), isFalse);
      expect(s.buildReminders(), isEmpty);
    });
  });
}

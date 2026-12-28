import 'package:flutter_test/flutter_test.dart';
import 'package:hablabz/logic/burn.dart';
import 'package:hablabz/logic/coach.dart';
import 'package:hablabz/logic/day_clock.dart';
import 'package:hablabz/logic/session_plan.dart';
import 'package:hablabz/logic/step_counter.dart';
import 'package:hablabz/logic/text.dart';
import 'package:hablabz/logic/workout.dart';
import 'package:hablabz/models/day.dart';
import 'package:hablabz/models/exercise.dart';
import 'package:hablabz/models/profile.dart';

// الشخص المذكور في الملخص: ذكر، 22 سنة، 175 سم، 78 كغم.
const p = Profile(weight: 78);

Coach coach(
  int now, {
  int steps = 0,
  List<Session> sessions = const [],
  Mood mood = Mood.ok,
  bool paused = false,
  Profile profile = p,
}) => Coach(
  profile: profile,
  now: now,
  paused: paused,
  day: DayRecord(
    key: '2026-12-29',
    mood: mood,
    samples: [StepSample(now, steps)],
    sessions: sessions,
  ),
);

final run10 = Session(
  id: 'a',
  name: 'الجري في المكان',
  at: 460,
  work: const {'run': 600},
  kcal: workBurn(p, const {'run': 600}),
);

void main() {
  group('أرقام التحقق من الملخص', () {
    test('الحرق والأهداف', () {
      expect(restingBurn(p), closeTo(1769, 1));
      expect(stepsBurn(p, 8000), closeTo(240, 1));
      expect(baseTarget(p), 338);
      expect(dayTarget(p, Mood.low), 237);
      expect(workBurn(p, {'run': 600}), closeTo(49, 1));
    });

    test('الأنثى أقل بـ166 في الراحة', () {
      expect(restingBurn(p) - restingBurn(p.copyWith(sex: Sex.female)), 166);
    });

    test('من عمر 60 لا يزيد الهدف على 7,000 خطوة', () {
      expect(baseSteps(p.copyWith(age: 60, goal: Goal.lose)), 7000);
      expect(baseSteps(p.copyWith(age: 59, goal: Goal.lose)), 9500);
    });

    test('لا تخفيف وزن لمن وزنه أقل من المعدل', () {
      final thin = p.copyWith(goal: Goal.lose).copyWith(weight: 50);
      expect(thin.goal, Goal.keep);
    });
  });

  group('قواعد التنبيه', () {
    test('مثال التصميم: التاسعة مساءً ينقص 120', () {
      final c = coach(1260, steps: 5620, sessions: [run10]);
      expect(c.burn.round(), 218);
      final j = c.judge();
      expect(j.verdict, Verdict.low);
      expect(j.missing, 120);
      final s = c.suggestions();
      expect(s.map((e) => e.minutes), [25, 17, 30]);
      expect(s.map((e) => e.full), [true, true, false]);
      expect(s.last.kcal, 83);
    });

    test('الترتيب', () {
      expect(coach(1260, paused: true).judge().verdict, Verdict.paused);
      expect(coach(1260, steps: 12000).judge().verdict, Verdict.reached);
      expect(coach(435).judge().verdict, Verdict.early);
      expect(coach(900).judge().verdict, Verdict.behind);
      expect(coach(900, steps: 6000).judge().verdict, Verdict.good);
      expect(coach(1400).judge().verdict, Verdict.bedtime);
      // عند 80% بالضبط
      expect(coach(420 + 792).judge().verdict, Verdict.low);
      expect(coach(420 + 791).judge().verdict, isNot(Verdict.low));
    });

    test('إنهاء تمرين يغيّر الحكم فورًا', () {
      final before = coach(1260, steps: 5620, sessions: [run10]);
      final walk = {'walk': 1680.0};
      final after = coach(
        1288,
        steps: 5620,
        sessions: [
          run10,
          Session(
            id: 'b',
            name: '',
            at: 1288,
            work: walk,
            kcal: workBurn(p, walk),
          ),
        ],
      );
      expect(before.judge().verdict, Verdict.low);
      expect(after.judge().verdict, Verdict.reached);
      expect(after.burn, greaterThan(before.burn));
    });

    test('لا نط حبل قرب النوم ولا للمتعب', () {
      bool rope(Coach c) => c.suggestions().any((s) => s.figure == 'rope');
      expect(rope(coach(1410 - 91)), isTrue);
      expect(rope(coach(1410 - 90)), isFalse);
      expect(rope(coach(900, mood: Mood.low)), isFalse);
    });

    test('الجلسة لا تتجاوز اختيار الشخص ولا وقت النوم ولا 30 دقيقة', () {
      for (var now = 480; now < 1500; now += 7) {
        for (final m in [0, 5, 10, 20]) {
          for (final mood in Mood.values) {
            for (final s in coach(now, mood: mood).suggestions(m)) {
              expect(s.minutes, lessThanOrEqualTo(30));
              expect(s.minutes, lessThanOrEqualTo(p.sleep - now - 15));
              if (m > 0) expect(s.minutes, lessThanOrEqualTo(m));
            }
          }
        }
      }
    });

    test('خطوات التمرين لا تُحسب مرتين', () {
      final work = {'walk': 600.0};
      final kcal = workBurn(p, work);
      final c = coach(
        1000,
        steps: 3000,
        sessions: [
          Session(
            id: 'w',
            name: '',
            at: 990,
            work: work,
            kcal: kcal,
            steps: 1100,
          ),
        ],
      );
      expect(c.burn, closeTo(stepsBurn(p, 1900) + kcal, .01));
      expect(c.day.steps, 3000);
    });
  });

  group('المؤقت', () {
    test('يعبر العمل والراحة ويحسب العمل وحده', () {
      final w = Workout(singleSession(exerciseById('squat')));
      w.advance(3);
      expect(w.phase, Phase.work);
      w.advance(45);
      expect(w.phase, Phase.rest);
      w.advance(20);
      expect(w.index, 1);
      w.advance(10000);
      expect(w.phase, Phase.finished);
      expect(w.done['squat'], closeTo(180, .01));
    });

    test('التوقف المؤقت والتخطي', () {
      final w = Workout(walkSession(10))..advance(3 + 60);
      w.paused = true;
      w.advance(100);
      expect(w.done['walk'], closeTo(60, .01));
      w.skip();
      expect(w.phase, Phase.finished);
    });
  });

  group('الأيام والخطوات', () {
    test('من ينام بعد منتصف الليل يبقى في يومه', () {
      final late = p.copyWith(sleep: 1530);
      final m = momentOf(DateTime(2026, 12, 29, 0, 40), late);
      expect(m.key, '2026-12-28');
      expect(m.minute, 1480);
      expect(momentOf(DateTime(2026, 12, 29, 0, 40), p).key, '2026-12-29');
    });

    test('الأسبوع يبدأ بالسبت', () {
      expect(weekStart(DateTime(2026, 12, 28)), DateTime(2026, 12, 26));
      expect(weekStart(DateTime(2026, 12, 26)), DateTime(2026, 12, 26));
      expect(weekDays[weekIndex(DateTime(2026, 12, 29))], 'الثلاثاء');
    });

    test('إعادة تشغيل الهاتف', () {
      expect(stepsBetween(5000, 5200), 200);
      expect(stepsBetween(5000, 30), 30);
    });

    test('توزيع الخطوات يحفظ المجموع', () {
      final from = DateTime(2026, 12, 27, 22),
          to = DateTime(2026, 12, 28, 8, 30);
      final m = spreadSteps(1000, from, to, p);
      expect(m, {'2026-12-27': 500, '2026-12-28': 500});
      expect(
        spreadSteps(
          777,
          DateTime(2026, 12, 20, 9),
          to,
          p,
        ).values.reduce((a, b) => a + b),
        777,
      );
      expect(spreadSteps(50, DateTime(2026, 12, 28, 7), to, p), {
        '2026-12-28': 50,
      });
    });
  });

  test('صياغة الأرقام', () {
    expect(kcalText(1), 'سعرة');
    expect(kcalText(7), '7 سعرات');
    expect(kcalText(1769), '1,769 سعرة');
    expect(clockText(1410), '11:30 م');
    expect(clockText(0), '12:00 ص');
    expect(durationText(150), 'ساعتان ونصف');
    expect(timerText(75), '1:15');
  });

  test('حمل العضلات يتجاهل المرونة', () {
    final load = muscleLoad([
      DayRecord(
        key: 'x',
        sessions: [
          Session(
            id: '1',
            name: '',
            at: 0,
            work: {'push': 660, 'sit': 6000},
            kcal: 0,
          ),
        ],
      ),
    ]);
    expect(load[0], closeTo(.5, .001));
    expect(load[6], 0);
  });
}

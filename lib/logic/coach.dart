// «المدرّب»: يقارن حرق اليوم بالمتوقع، ويقرر التنبيه، ويقترح التمرين المناسب.
import 'dart:math';

import '../models/day.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import 'burn.dart';
import 'session_plan.dart';
import 'text.dart';

enum Verdict { paused, reached, bedtime, low, early, behind, good }

class Judgement {
  const Judgement(this.verdict, this.missing, this.title, this.body);
  final Verdict verdict;
  final int missing; // سعرات ناقصة
  final String title;
  final String body;

  bool get needsAction => verdict == Verdict.low || verdict == Verdict.behind;
  bool get canSuggest =>
      needsAction || verdict == Verdict.early || verdict == Verdict.good;
}

/// اقتراح تمرين يغطي الناقص.
class Suggestion {
  const Suggestion(this.figure, this.name, this.session, this.kcal, this.full);
  final String figure;
  final String name;
  final List<Round> session;
  final int kcal;
  final bool full; // يكمل الناقص كله

  int get minutes => sessionMinutes(session);
}

class RhythmItem {
  const RhythmItem(this.at, this.title, this.body, this.action, this.done);
  final int at;
  final String title;
  final String body;

  /// معرّف تمرين، أو plan أو ways.
  final String action;
  final bool done;
}

class Coach {
  const Coach({
    required this.profile,
    required this.day,
    required this.now,
    this.paused = false,
  });

  final Profile profile;
  final DayRecord day;
  final int now;
  final bool paused;

  int get target => dayTarget(profile, day.mood);
  int get stepGoal => daySteps(profile, day.mood);

  /// ما مضى من اليوم بين الاستيقاظ والنوم.
  double dayPart(num t) => (t - profile.wake) / (profile.sleep - profile.wake);

  int sensorStepsAt(num t) {
    var before = StepSample(min(profile.wake, now), 0);
    for (final s in day.samples) {
      if (s.at > t) {
        if (s.at <= before.at || t <= before.at) return before.steps;
        final f = (t - before.at) / (s.at - before.at);
        return (before.steps + (s.steps - before.steps) * f).round();
      }
      before = s;
    }
    return before.steps;
  }

  /// حرق الحركة حتى الدقيقة [t]: الخطوات والتمارين.
  double burnAt(num t) {
    var steps = sensorStepsAt(t).toDouble();
    for (final m in day.manual) {
      if (m.at <= t) steps += m.count;
    }
    var kcal = 0.0;
    for (final s in day.sessions) {
      final length = max(1.0, s.seconds / 60);
      final part = ((t - s.at + length) / length).clamp(0.0, 1.0);
      kcal += s.kcal * part;
      steps -= s.steps * part;
    }
    return max(0, stepsBurn(profile, max(0, steps))) + kcal;
  }

  double get burn => burnAt(now);

  double get stepsKcal => burn - day.sessions.fold(0.0, (a, s) => a + s.kcal);
  double get exerciseKcal => day.sessions.fold(0.0, (a, s) => a + s.kcal);
  double get restKcal => restingBurn(profile) * min(now, 1440) / 1440;

  static const _curve = [
    (0.0, 0.0),
    (.1, .08),
    (.3, .27),
    (.5, .5),
    (.75, .78),
    (.9, .95),
    (1.0, 1.0),
  ];

  /// الحرق المتوقع حتى الدقيقة [t].
  double expectedAt(num t) {
    final u = dayPart(t).clamp(0.0, 1.0);
    for (var i = 1; i < _curve.length; i++) {
      if (u <= _curve[i].$1) {
        final (a, b) = _curve[i - 1];
        final (c, d) = _curve[i];
        return target * (b + (d - b) * (u - a) / (c - a));
      }
    }
    return target.toDouble();
  }

  /// قواعد التنبيه بالترتيب المكتوب في الملخص.
  Judgement judge([int? at]) {
    final t = at ?? now;
    final a = burnAt(t);
    final missing = (target - a).ceil();
    final part = dayPart(t);
    final late = (expectedAt(t) - a).round();
    if (paused) {
      return const Judgement(
        Verdict.paused,
        0,
        'خطتك متوقفة مؤقتًا',
        'لا تنبيهات حتى تستأنفها، وتبقى خطواتك محسوبة.',
      );
    }
    if (missing <= 0) {
      return const Judgement(
        Verdict.reached,
        0,
        'بلغت حرق اليوم',
        'ما تبقى من يومك للراحة.',
      );
    }
    if (t > profile.sleep - 20) {
      return Judgement(
        Verdict.bedtime,
        missing,
        'حان وقت الراحة',
        'نقصت ${kcalText(missing)} اليوم، ولا داعي لتعويضها الليلة.',
      );
    }
    if (part >= .8) {
      return Judgement(
        Verdict.low,
        missing,
        'حرق اليوم غير كافٍ',
        'ينقصك ${kcalText(missing)}، وما زال في يومك وقت.',
      );
    }
    if (part < .12) {
      return Judgement(
        Verdict.early,
        missing,
        'يومك بدأ للتو',
        'هدفك ${stepsText(stepGoal)} و${minutesText(dayMinutes(profile, day.mood))} تمرين.',
      );
    }
    if (late > target * .1) {
      return Judgement(
        Verdict.behind,
        late,
        'متأخر ${kcalText(late)} عن هذا الوقت',
        'تمرين قصير الآن يعيدك إلى مسارك.',
      );
    }
    return Judgement(
      Verdict.good,
      missing,
      'يومك يسير جيدًا',
      'باقي ${kcalText(missing)} حتى المساء.',
    );
  }

  /// تمارين تناسب الوقت. [minutes] صفر يعني «حتى الهدف».
  List<Suggestion> suggestions([int minutes = 0]) {
    final j = judge();
    final untilSleep = profile.sleep - now;
    final cap = min(30, untilSleep - 15);
    if (!j.canSuggest || cap < 1) return const [];
    final tired = day.mood == Mood.low;
    final nearSleep = untilSleep <= 90;

    Suggestion fit(String figure, String name, List<Round> Function(int) of) {
      int m;
      if (minutes > 0) {
        final limit = min(minutes, cap);
        m = limit;
        while (m > 1 && sessionMinutes(of(m)) > limit) {
          m--;
        }
      } else {
        m = 1;
        while (m < cap && sessionBurn(profile, of(m)) < j.missing) {
          m++;
        }
        while (m > 1 && sessionMinutes(of(m)) > cap) {
          m--;
        }
      }
      final session = of(m);
      final kcal = min(j.missing, sessionBurn(profile, session).round());
      return Suggestion(figure, name, session, kcal, kcal >= j.missing);
    }

    return [
      fit('walk', 'مشي سريع', walkSession),
      if (!nearSleep && !tired)
        fit(
          'rope',
          'نط الحبل',
          (m) => mixedSession(['rope'], m, work: 60, rest: 20),
        ),
      fit(
        'squat',
        dayPart(now) > .75 || tired ? 'جلسة هادئة' : 'جلسة قوة منزلية',
        (m) => mixedSession(calmSet, m),
      ),
      if (nearSleep || tired)
        fit(
          'sit',
          nearSleep ? 'تمدد قبل النوم' : 'تمدد خفيف',
          (m) => mixedSession(kindSets[Kind.flex]!, min(m, 12)),
        ),
    ];
  }

  /// مواعيد التنبيه الثلاثة: صباحًا، ومنتصف اليوم، ومساءً.
  static List<int> reminderTimes(Profile p) => [
    p.wake + 15,
    p.wake + ((p.sleep - p.wake) * .45).round(),
    p.sleep - 150,
  ];

  /// إيقاع اليوم من الاستيقاظ إلى النوم.
  List<RhythmItem> rhythm(PlanDay plan) {
    final wake = profile.wake, length = profile.sleep - wake;
    int at(double part) => wake + (length * part / 15).round() * 15;
    Session? between(num a, num b) =>
        day.sessions.where((s) => s.at >= a && s.at < b).firstOrNull;

    final morning = between(wake, wake + length * .3);
    final reached = judge().verdict == Verdict.reached;
    final planned =
        plan.kind != Kind.rest && day.exerciseMinutes >= plan.minutes * .8;
    return [
      RhythmItem(
        wake + 40,
        morning?.name ?? 'حركة الصباح',
        morning == null
            ? 'عشر دقائق توقظ جسمك.'
            : 'أنجزته، ${kcalText(morning.kcal)}',
        'run',
        morning != null,
      ),
      RhythmItem(
        at(.42),
        'مشي بعد الغداء',
        'عشر دقائق بعد الأكل.',
        'walk',
        between(wake + length * .35, wake + length * .6) != null,
      ),
      if (plan.kind != Kind.rest)
        RhythmItem(
          plan.morning ? wake + 90 : at(.68),
          'تمرين اليوم: ${plan.kind.label}',
          '${minutesText(plan.minutes)} من جدولك.',
          'plan',
          planned,
        ),
      RhythmItem(
        profile.sleep - 150,
        'مراجعة المساء',
        reached ? 'اكتمل حرق اليوم.' : 'نحسب حرقك ونكمّل الناقص.',
        'ways',
        reached,
      ),
      RhythmItem(
        profile.sleep - 40,
        'تمدد قبل النوم',
        'خمس دقائق تهدئ جسمك.',
        'sit',
        between(profile.sleep - 60, profile.sleep + 60) != null,
      ),
    ]..sort((a, b) => a.at.compareTo(b.at));
  }
}

/// حمل كل عضلة خلال الأسبوع، من 0 إلى 1. لا تدخل فيه تمارين المرونة.
List<double> muscleLoad(Iterable<DayRecord> days) {
  final load = List.filled(muscleNames.length, 0.0);
  for (final d in days) {
    for (final s in d.sessions) {
      s.work.forEach((id, seconds) {
        final e = exerciseById(id);
        if (e.kind == Kind.flex) return;
        for (var i = 0; i < load.length; i++) {
          load[i] += e.muscles[i] * seconds / 60;
        }
      });
    }
  }
  return [for (final v in load) min(1, v / 22)];
}

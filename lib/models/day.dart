// ما يُحفظ على الهاتف: سجل كل يوم، والجدول الأسبوعي، والوزن.
import 'exercise.dart';

/// حالة الجسم تغيّر هدف اليوم فقط. المعاملات تقدير منّا.
enum Mood {
  up('نشيط', 1.15),
  ok('عادي', 1),
  low('متعب', .7);

  const Mood(this.label, this.factor);
  final String label;
  final double factor;
}

/// جلسة تمرين منتهية.
class Session {
  const Session({
    required this.id,
    required this.name,
    required this.at,
    required this.work,
    required this.kcal,
    this.steps = 0,
  });

  final String id;
  final String name;
  final int at; // دقيقة الانتهاء من اليوم
  final Map<String, double> work; // التمرين: ثواني العمل
  final double kcal;

  /// خطوات عدّها الحساس أثناء الجلسة. حرقها محسوب في التمرين فلا يُحسب مرتين.
  final int steps;

  double get seconds => work.values.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'at': at,
    'work': work,
    'kcal': kcal,
    'steps': steps,
  };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
    id: j['id'],
    name: j['name'],
    at: j['at'],
    work: {
      for (final e in (j['work'] as Map).entries)
        e.key as String: (e.value as num).toDouble(),
    },
    kcal: (j['kcal'] as num).toDouble(),
    steps: j['steps'],
  );
}

/// خطوات أضافها الشخص بيده.
class ManualSteps {
  const ManualSteps({required this.id, required this.at, required this.count});
  final String id;
  final int at;
  final int count;

  Map<String, dynamic> toJson() => {'id': id, 'at': at, 'count': count};
  factory ManualSteps.fromJson(Map<String, dynamic> j) =>
      ManualSteps(id: j['id'], at: j['at'], count: j['count']);
}

/// قراءة لخطوات الحساس عند دقيقة معينة، يُرسم منها منحنى اليوم.
class StepSample {
  const StepSample(this.at, this.steps);
  final int at;
  final int steps;
}

class DayRecord {
  const DayRecord({
    required this.key,
    this.samples = const [],
    this.manual = const [],
    this.sessions = const [],
    this.mood = Mood.ok,
    this.burn = 0,
    this.target = 0,
    this.stepGoal = 0,
  });

  final String key; // مثل 2026-12-28
  final List<StepSample> samples;
  final List<ManualSteps> manual;
  final List<Session> sessions;
  final Mood mood;

  // نتيجة اليوم كما كانت وقتها. تغيير الوزن أو الهدف لاحقًا لا يغيّر الماضي.
  final double burn;
  final int target;
  final int stepGoal;

  int get sensorSteps => samples.isEmpty ? 0 : samples.last.steps;
  int get manualSteps => manual.fold(0, (a, m) => a + m.count);
  int get steps => sensorSteps + manualSteps;
  double get exerciseMinutes =>
      sessions.fold(0.0, (a, s) => a + s.seconds) / 60;

  DayRecord copyWith({
    List<StepSample>? samples,
    List<ManualSteps>? manual,
    List<Session>? sessions,
    Mood? mood,
    double? burn,
    int? target,
    int? stepGoal,
  }) => DayRecord(
    key: key,
    samples: samples ?? this.samples,
    manual: manual ?? this.manual,
    sessions: sessions ?? this.sessions,
    mood: mood ?? this.mood,
    burn: burn ?? this.burn,
    target: target ?? this.target,
    stepGoal: stepGoal ?? this.stepGoal,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'samples': [
      for (final s in samples) [s.at, s.steps],
    ],
    'manual': [for (final m in manual) m.toJson()],
    'sessions': [for (final s in sessions) s.toJson()],
    'mood': mood.name,
    'burn': burn,
    'target': target,
    'stepGoal': stepGoal,
  };

  factory DayRecord.fromJson(Map<String, dynamic> j) => DayRecord(
    key: j['key'],
    samples: [
      for (final s in j['samples'] as List)
        StepSample(s[0] as int, s[1] as int),
    ],
    manual: [for (final m in j['manual'] as List) ManualSteps.fromJson(m)],
    sessions: [for (final s in j['sessions'] as List) Session.fromJson(s)],
    mood: Mood.values.byName(j['mood']),
    burn: (j['burn'] as num).toDouble(),
    target: j['target'],
    stepGoal: j['stepGoal'],
  );
}

/// يوم في الجدول الأسبوعي.
class PlanDay {
  const PlanDay(this.kind, this.minutes, {this.morning = false});
  final Kind kind;
  final int minutes;
  final bool morning;

  PlanDay copyWith({Kind? kind, int? minutes, bool? morning}) => PlanDay(
    kind ?? this.kind,
    minutes ?? this.minutes,
    morning: morning ?? this.morning,
  );

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'minutes': minutes,
    'morning': morning,
  };
  factory PlanDay.fromJson(Map<String, dynamic> j) => PlanDay(
    Kind.values.byName(j['kind']),
    j['minutes'],
    morning: j['morning'],
  );
}

/// يبدأ الأسبوع بالسبت.
const defaultPlan = [
  PlanDay(Kind.cardio, 25),
  PlanDay(Kind.strength, 20),
  PlanDay(Kind.flex, 15, morning: true),
  PlanDay(Kind.strength, 20),
  PlanDay(Kind.cardio, 25),
  PlanDay(Kind.balance, 15, morning: true),
  PlanDay(Kind.rest, 0),
];

class WeightEntry {
  const WeightEntry({required this.id, required this.day, required this.kg});
  final String id;
  final String day;
  final double kg;

  Map<String, dynamic> toJson() => {'id': id, 'day': day, 'kg': kg};
  factory WeightEntry.fromJson(Map<String, dynamic> j) =>
      WeightEntry(id: j['id'], day: j['day'], kg: (j['kg'] as num).toDouble());
}

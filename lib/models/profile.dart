// بيانات الشخص التي يُحسب منها كل شيء.

enum Sex { male, female }

/// الهدف: الخطوات ودقائق التمرين في اليوم.
enum Goal {
  keep('أحافظ على صحتي', 'حركة يومية ثابتة ومتوازنة.', 8000, 25),
  lose('أخفف وزني', 'خطوات أكثر وحرق أعلى قليلًا.', 9500, 35),
  fit('أرفع لياقتي', 'وقت أطول للتمارين.', 8000, 40);

  const Goal(this.title, this.about, this.steps, this.minutes);
  final String title;
  final String about;
  final int steps;
  final int minutes;
}

class Profile {
  const Profile({
    this.sex = Sex.male,
    this.age = 22,
    this.height = 175,
    this.weight = 75,
    this.wake = 420,
    this.sleep = 1410,
    this.goal = Goal.keep,
  });

  final Sex sex;
  final int age;
  final int height; // سم
  final double weight; // كغم
  final int wake; // دقائق منذ منتصف الليل
  final int sleep; // قد تتجاوز 1440 لمن ينام بعد منتصف الليل
  final Goal goal;

  // حدود الإدخال
  static const ageMin = 18, ageMax = 80;
  static const heightMin = 140, heightMax = 205;
  static const weightMin = 40.0, weightMax = 160.0;
  static const wakeMin = 240, wakeMax = 660;
  static const sleepMin = 1230, sleepMax = 1560;

  double get bmi => weight / (height / 100 * (height / 100));

  /// لا نعرض تخفيف الوزن لمن وزنه أقل من المعدل.
  bool get canLose => bmi >= 18.5;

  Profile copyWith({
    Sex? sex,
    int? age,
    int? height,
    double? weight,
    int? wake,
    int? sleep,
    Goal? goal,
  }) {
    final p = Profile(
      sex: sex ?? this.sex,
      age: (age ?? this.age).clamp(ageMin, ageMax),
      height: (height ?? this.height).clamp(heightMin, heightMax),
      weight: (weight ?? this.weight).clamp(weightMin, weightMax),
      wake: (wake ?? this.wake).clamp(wakeMin, wakeMax),
      sleep: (sleep ?? this.sleep).clamp(sleepMin, sleepMax),
      goal: goal ?? this.goal,
    );
    if (p.goal == Goal.lose && !p.canLose) return p.copyWith(goal: Goal.keep);
    return p;
  }

  Map<String, dynamic> toJson() => {
    'sex': sex.name,
    'age': age,
    'height': height,
    'weight': weight,
    'wake': wake,
    'sleep': sleep,
    'goal': goal.name,
  };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    sex: Sex.values.byName(j['sex']),
    age: j['age'],
    height: j['height'],
    weight: (j['weight'] as num).toDouble(),
    wake: j['wake'],
    sleep: j['sleep'],
    goal: Goal.values.byName(j['goal']),
  );
}

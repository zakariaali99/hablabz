// قائمة التمارين وشرحها، وتوزيع العضلات عليها.

enum Kind {
  cardio('حرق', 'run'),
  strength('قوة', 'push'),
  flex('مرونة', 'sit'),
  balance('توازن', 'tree'),
  rest('راحة', '');

  const Kind(this.label, this.figure);
  final String label;

  /// التمرين الذي يمثّل هذا النوع في الصور.
  final String figure;
}

class Exercise {
  const Exercise({
    required this.id,
    required this.kind,
    required this.name,
    required this.met,
    required this.work,
    required this.rounds,
    required this.rest,
    required this.calm,
    required this.steps,
    required this.tip,
    required this.muscles,
  });

  final String id;
  final Kind kind;
  final String name;

  /// شدة التمرين من مرجع الأنشطة البدنية 2024.
  final double met;
  final int work; // ثوانٍ في الجولة
  final int rounds;
  final int rest; // ثوانٍ بين الجولات
  final bool calm; // مناسب لليل
  final List<String> steps;
  final String tip;

  /// مقدار عمل كل عضلة من 0 إلى 1، بترتيب [muscleNames]. تقدير منّا لا من دراسة.
  final List<double> muscles;
}

const muscleNames = [
  'الصدر',
  'البطن',
  'الذراعان',
  'الكتفان',
  'الظهر',
  'الوركان',
  'الفخذان',
  'الساقان',
];

const exercises = [
  Exercise(
    id: 'walk',
    kind: Kind.cardio,
    name: 'مشي سريع',
    met: 4.8,
    work: 600,
    rounds: 1,
    rest: 0,
    calm: true,
    steps: [
      'امشِ بخطوة أسرع من عادتك.',
      'حرّك ذراعيك مع خطواتك.',
      'تنفّس بحيث تقدر على الكلام.',
    ],
    tip: 'في البيت يكفي المشي في المكان بالإيقاع نفسه.',
    muscles: [0, 0, 0, 0, 0, .4, .5, .7],
  ),
  Exercise(
    id: 'rope',
    kind: Kind.cardio,
    name: 'نط الحبل',
    met: 8.3,
    work: 45,
    rounds: 5,
    rest: 20,
    calm: false,
    steps: [
      'أمسك المقبضين بجانب وركيك.',
      'أدر الحبل من معصميك.',
      'اقفز قفزة صغيرة بكلتا القدمين.',
    ],
    tip: 'يمكنك أداء الحركة نفسها بدون حبل.',
    muscles: [0, .3, .4, .5, 0, 0, .6, 1],
  ),
  Exercise(
    id: 'run',
    kind: Kind.cardio,
    name: 'الجري في المكان',
    met: 4.8,
    work: 60,
    rounds: 4,
    rest: 20,
    calm: false,
    steps: [
      'قف مستقيمًا وانظر أمامك.',
      'ارفع ركبة ثم الأخرى.',
      'حرّك ذراعيك عكس ساقيك.',
    ],
    tip: 'انزل على مقدمة قدمك لتخفف الصدمة.',
    muscles: [0, .3, 0, 0, 0, .5, .8, .8],
  ),
  Exercise(
    id: 'squat',
    kind: Kind.strength,
    name: 'القرفصاء',
    met: 3.8,
    work: 45,
    rounds: 4,
    rest: 20,
    calm: true,
    steps: [
      'افتح قدميك بعرض كتفيك.',
      'انزل كأنك تجلس على كرسي.',
      'اصعد ببطء وظهرك مستقيم.',
    ],
    tip: 'أبقِ كعبيك على الأرض طوال الحركة.',
    muscles: [0, .4, 0, 0, .3, 1, 1, 0],
  ),
  Exercise(
    id: 'push',
    kind: Kind.strength,
    name: 'تمرين الضغط',
    met: 3.8,
    work: 30,
    rounds: 4,
    rest: 25,
    calm: true,
    steps: [
      'ضع كفيك تحت كتفيك.',
      'انزل حتى يقترب صدرك من الأرض.',
      'ادفع الأرض وعُد إلى الأعلى.',
    ],
    tip: 'إن كان صعبًا فاسند ركبتيك إلى الأرض.',
    muscles: [1, .5, .8, .7, 0, 0, 0, 0],
  ),
  Exercise(
    id: 'plank',
    kind: Kind.strength,
    name: 'لوح الثبات',
    met: 2.8,
    work: 30,
    rounds: 4,
    rest: 20,
    calm: true,
    steps: [
      'استند إلى ساعديك وأصابع قدميك.',
      'اجعل جسمك خطًا مستقيمًا.',
      'اثبت وتنفّس بهدوء.',
    ],
    tip: 'لا ترفع وركيك ولا تتركهما ينزلان.',
    muscles: [0, 1, 0, .5, .4, 0, 0, 0],
  ),
  Exercise(
    id: 'toe',
    kind: Kind.flex,
    name: 'لمس القدمين',
    met: 2.3,
    work: 30,
    rounds: 4,
    rest: 10,
    calm: true,
    steps: [
      'قف وقدماك متقاربتان.',
      'انحنِ ببطء من الورك.',
      'اقترب من قدميك قدر ما يريحك.',
    ],
    tip: 'توقف عند الشد الخفيف، قبل الألم.',
    muscles: [0, 0, 0, 0, .5, 0, .7, .6],
  ),
  Exercise(
    id: 'sit',
    kind: Kind.flex,
    name: 'التمدد جالسًا',
    met: 2.3,
    work: 40,
    rounds: 4,
    rest: 10,
    calm: true,
    steps: [
      'اجلس ومدّ ساقيك أمامك.',
      'مدّ يديك نحو قدميك.',
      'اثبت وتنفّس ببطء.',
    ],
    tip: 'اثنِ ركبتيك قليلًا إن لزم.',
    muscles: [0, 0, 0, 0, .5, 0, .8, .5],
  ),
  Exercise(
    id: 'tree',
    kind: Kind.balance,
    name: 'وقفة الشجرة',
    met: 2.3,
    work: 30,
    rounds: 4,
    rest: 10,
    calm: true,
    steps: [
      'قف على قدم واحدة.',
      'ضع القدم الأخرى على ساقك.',
      'ارفع يديك فوق رأسك.',
    ],
    tip: 'ثبّت نظرك على نقطة أمامك.',
    muscles: [0, .5, 0, 0, 0, .3, .4, .6],
  ),
  Exercise(
    id: 'lean',
    kind: Kind.balance,
    name: 'الميزان',
    met: 2.3,
    work: 30,
    rounds: 4,
    rest: 10,
    calm: true,
    steps: [
      'قف على قدم واحدة.',
      'مِل إلى الأمام وارفع ساقك خلفك.',
      'عُد ببطء إلى الوقوف.',
    ],
    tip: 'قف قرب جدار في البداية.',
    muscles: [0, .5, 0, 0, .6, .8, .5, 0],
  ),
];

Exercise exerciseById(String id) => exercises.firstWhere((e) => e.id == id);

/// أكثر ثلاث عضلات عملًا.
List<String> topMuscles(List<double> w) {
  final order = [
    for (var i = 0; i < w.length; i++)
      if (w[i] >= .4) i,
  ]..sort((a, b) => w[b] != w[a] ? w[b].compareTo(w[a]) : a - b);
  return [for (final i in order.take(3)) muscleNames[i]];
}

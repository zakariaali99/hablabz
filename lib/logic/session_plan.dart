// بناء جلسة التمرين كقائمة فترات: عمل ثم راحة.
import '../models/exercise.dart';
import '../models/profile.dart';
import 'burn.dart';

class Round {
  const Round(this.exercise, this.work, this.rest);
  final String exercise;
  final int work;
  final int rest;
}

/// جلسة لتمرين واحد بجولاته المعتادة.
List<Round> singleSession(Exercise e) => [
  for (var i = 0; i < e.rounds; i++)
    Round(e.id, e.work, i < e.rounds - 1 ? e.rest : 0),
];

/// جلسة تتناوب فيها التمارين مدة [minutes].
List<Round> mixedSession(
  List<String> ids,
  int minutes, {
  int work = 50,
  int rest = 10,
}) {
  final n = (minutes * 60 / (work + rest)).round();
  return [
    for (var i = 0; i < (n < 1 ? 1 : n); i++)
      Round(ids[i % ids.length], work, rest),
  ];
}

List<Round> walkSession(int minutes) => [Round('walk', minutes * 60, 0)];

/// تمارين كل نوع في الجدول الأسبوعي.
const kindSets = {
  Kind.cardio: ['run', 'rope'],
  Kind.strength: ['squat', 'push', 'plank'],
  Kind.flex: ['toe', 'sit'],
  Kind.balance: ['tree', 'lean'],
};
const calmSet = ['squat', 'push', 'squat', 'plank'];

double sessionBurn(Profile p, List<Round> q) =>
    q.fold(0, (a, i) => a + burnPerSecond(p, i.exercise) * i.work);

int sessionMinutes(List<Round> q) {
  final m = (q.fold(0, (a, i) => a + i.work + i.rest) / 60).round();
  return m < 1 ? 1 : m;
}

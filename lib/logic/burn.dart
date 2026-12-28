// معادلات الحرق. المصادر في BRIEF.md.
import 'dart:math';

import '../models/day.dart';
import '../models/exercise.dart';
import '../models/profile.dart';

/// حرق الجسم في الراحة ليوم كامل (ميفلين وسانت جيور 1990).
double restingBurn(Profile p) =>
    10 * p.weight +
    6.25 * p.height -
    5 * p.age +
    (p.sex == Sex.male ? 5 : -161);

/// حرق الخطوات الصافي، أي بدون حرق الراحة.
double stepsBurn(Profile p, num steps) {
  final stride = p.height / 100 * (p.sex == Sex.male ? .415 : .413);
  return steps * stride / 1000 * p.weight * .53;
}

/// حرق التمرين الصافي في الثانية. طُرح الواحد لأن حرق الراحة محسوب وحده.
double burnPerSecond(Profile p, String exerciseId) =>
    (exerciseById(exerciseId).met - 1) * p.weight / 3600;

double workBurn(Profile p, Map<String, double> work) =>
    work.entries.fold(0, (sum, e) => sum + burnPerSecond(p, e.key) * e.value);

/// هدف الخطوات قبل حساب حالة الجسم.
int baseSteps(Profile p) =>
    p.age >= 60 ? min(7000, p.goal.steps) : p.goal.steps;

/// هدف الحركة قبل حساب حالة الجسم.
int baseTarget(Profile p) =>
    (stepsBurn(p, baseSteps(p)) + p.goal.minutes * 3 * p.weight / 60).round();

int dayTarget(Profile p, Mood mood) => (baseTarget(p) * mood.factor).round();

int daySteps(Profile p, Mood mood) =>
    (baseSteps(p) * mood.factor / 100).round() * 100;

int dayMinutes(Profile p, Mood mood) => (p.goal.minutes * mood.factor).round();

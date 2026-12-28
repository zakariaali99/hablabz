// مؤقت التمرين. لا يعرف شيئًا عن الواجهة، لذلك يسهل اختباره.
import 'dart:math';

import 'session_plan.dart';

enum Phase { ready, work, rest, finished }

class Workout {
  Workout(this.intervals);

  final List<Round> intervals;
  int index = 0;
  Phase phase = Phase.ready;
  double left = 3; // ثوانٍ باقية في هذه الفترة
  bool paused = false;

  /// ثواني العمل المنجزة لكل تمرين.
  final Map<String, double> done = {};

  Round get current => intervals[index];
  Round? get next => index + 1 < intervals.length ? intervals[index + 1] : null;

  /// يقدّم المؤقت. إن مرّ وقت طويل والشاشة مغلقة يعبر عدة فترات دفعة واحدة.
  void advance(double seconds) {
    while (!paused && phase != Phase.finished && seconds > 0) {
      final step = min(left, seconds);
      if (phase == Phase.work) {
        done[current.exercise] = (done[current.exercise] ?? 0) + step;
      }
      left -= step;
      seconds -= step;
      if (left <= .001) skip();
    }
  }

  /// ينتقل إلى الفترة التالية.
  void skip() {
    if (phase == Phase.finished) return;
    if (phase == Phase.ready) {
      _work();
    } else if (phase == Phase.work && current.rest > 0 && next != null) {
      phase = Phase.rest;
      left = current.rest.toDouble();
    } else if (next == null) {
      phase = Phase.finished;
      left = 0;
    } else {
      index++;
      _work();
    }
  }

  void _work() {
    phase = Phase.work;
    left = current.work.toDouble();
  }

  /// ما مضى من الفترة الحالية، من 0 إلى 1.
  double get progress => switch (phase) {
    Phase.ready => 0,
    Phase.work => 1 - left / current.work,
    _ => 1,
  };
}

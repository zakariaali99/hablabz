// أثناء التمرين: مؤقت وراحة وسعرات حية، ثم شاشة النهاية.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/burn.dart';
import '../logic/coach.dart';
import '../logic/session_plan.dart';
import '../logic/text.dart';
import '../logic/workout.dart';
import '../models/day.dart';
import '../models/exercise.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'welcome.dart';

void startWorkout(BuildContext context, List<Round> session, String name) =>
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutScreen(session: session, name: name),
      ),
    );

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.session, required this.name});
  final List<Round> session;
  final String name;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late final Workout workout = Workout(widget.session);
  late final AppStore store = StoreScope.read(context);
  late final String _dayKey = store.moment.key;
  late final int _stepsBefore = store.today.sensorSteps;
  late DateTime _last = store.clock;
  Timer? _timer;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    // نقرأ القيم الآن لا عند أول استعمال لها في النهاية.
    _dayKey;
    _stepsBefore;
    _last;
    unawaited(store.device.keepAwake(true));
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(store.device.keepAwake(false));
    super.dispose();
  }

  void _tick() {
    // نقيس بالساعة، فلا يتأخر المؤقت إن أُغلقت الشاشة.
    final now = store.clock;
    final seconds = now.difference(_last).inMilliseconds / 1000;
    _last = now;
    if (_asking || workout.paused || seconds <= 0) return;
    _move(() => workout.advance(seconds));
  }

  void _move(VoidCallback change) {
    final before = (workout.phase, workout.index);
    setState(change);
    if (workout.phase == Phase.finished) {
      _finish();
    } else if (before != (workout.phase, workout.index)) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  double get _burned => workBurn(store.profile, workout.done);

  void _finish() {
    _timer?.cancel();
    if (_burned < 1) return Navigator.of(context).pop();
    unawaited(HapticFeedback.heavyImpact());
    final sameDay = store.moment.key == _dayKey;
    final steps = sameDay ? store.today.sensorSteps - _stepsBefore : 0;
    final saved = store.addSession(
      name: widget.name,
      work: workout.done,
      steps: steps < 0 ? 0 : steps,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DoneScreen(session: saved)),
    );
  }

  Future<void> _askStop() async {
    if (_asking) return;
    _asking = true;
    final can = _burned >= 1;
    final answer = await openSheet<String>(
      context,
      Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تريد التوقف هنا؟', style: T.h1),
            Text(
              can
                  ? 'أنجزت ${kcalText(_burned)} حتى الآن، ويمكنك حفظها.'
                  : 'لم تبدأ الحرق بعد، فلا يوجد ما يُحفظ.',
              style: const TextStyle(color: C.soft),
            ),
            const SizedBox(height: 18),
            BigButton('أكمل التمرين', onTap: () => Navigator.pop(context)),
            const SizedBox(height: 10),
            if (can) ...[
              BigButton(
                'احفظ وتوقف',
                look: ButtonLook.quiet,
                onTap: () => Navigator.pop(context, 'save'),
              ),
              const SizedBox(height: 10),
            ],
            BigButton(
              can ? 'توقف بدون حفظ' : 'توقف',
              look: ButtonLook.quiet,
              onTap: () => Navigator.pop(context, 'drop'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    _asking = false;
    _last = store.clock;
    if (answer == 'save') _finish();
    if (answer == 'drop') Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final w = workout, e = exerciseById(w.current.exercise), next = w.next;
    final rest = w.phase == Phase.rest, ready = w.phase == Phase.ready;
    final shown = rest && next != null ? next.exercise : e.id;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _askStop();
      },
      child: DarkPage(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
        child: Column(
          children: [
            Row(
              children: [
                IconTap(Icons.close_rounded, 'إنهاء', onTap: _askStop),
                Expanded(
                  child: Text(
                    rest
                        ? 'راحة'
                        : ready
                        ? 'استعد'
                        : e.name,
                    textAlign: TextAlign.center,
                    style: T.bold.copyWith(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 8),
            _Segments(workout: w),
            Expanded(
              child: MovingFigure(
                shown,
                sex: store.profile.sex,
                playing: w.phase == Phase.work && !w.paused,
              ),
            ),
            Semantics(
              label: 'الوقت الباقي',
              child: Text(timerText(w.left), style: T.number(82)),
            ),
            Text(
              rest && next != null
                  ? 'التالي: ${exerciseById(next.exercise).name}'
                  : w.intervals.length > 1
                  ? 'الفترة ${w.index + 1} من ${w.intervals.length}'
                  : e.tip,
              textAlign: TextAlign.center,
              style: const TextStyle(color: C.onDark),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Pair('${_burned.round()}', 'سعرة حرقتها'),
                Pair(
                  '${sessionBurn(store.profile, w.intervals).round()}',
                  'سعرة الجلسة',
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    w.paused ? 'أكمل' : 'توقف مؤقتًا',
                    look: ButtonLook.amber,
                    onTap: () => setState(() => w.paused = !w.paused),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BigButton(
                    rest
                        ? 'تخطَّ الراحة'
                        : ready
                        ? 'ابدأ الآن'
                        : next == null
                        ? 'أنهِ التمرين'
                        : 'الفترة التالية',
                    look: ButtonLook.glass,
                    onTap: () => _move(w.skip),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.workout});
  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final n = workout.intervals.length;
    return Row(
      children: [
        for (var i = 0; i < n; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: n > 24 ? 1 : 2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  color: C.amber,
                  backgroundColor: Colors.white24,
                  value: i < workout.index
                      ? 1
                      : i == workout.index
                      ? workout.progress
                      : 0,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// رقم وتحته وصفه، في الوسط.
class Pair extends StatelessWidget {
  const Pair(this.value, this.label, {super.key, this.size = 25});
  final String value;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: T.number(size)),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: C.onDark, fontSize: 14),
        ),
      ],
    ),
  );
}

class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key, required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final coach = store.coach, j = coach.judge();
    final reached = j.verdict == Verdict.reached;
    void home() {
      store.openTab(0);
      Navigator.popUntil(context, (r) => r.isFirst);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) home();
      },
      child: DarkPage(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              reached ? 'اكتمل حرق اليوم' : 'أُضيف إلى يومك',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: MovingFigure('rope', sex: store.profile.sex, zoom: 1.15),
            ),
            Row(
              children: [
                Pair('${session.kcal.round()}', 'سعرة في هذه الجلسة', size: 46),
                Pair(grouped(coach.burn), 'من ${coach.target} اليوم', size: 46),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              store.paused
                  ? 'خطتك متوقفة، وما تحركته محسوب.'
                  : reached
                  ? 'أحسنت، ما تبقى من يومك للراحة.'
                  : 'باقي ${kcalText((coach.target - coach.burn).ceil())} على هدفك.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            BigButton('العودة إلى يومي', look: ButtonLook.amber, onTap: home),
          ],
        ),
      ),
    );
  }
}

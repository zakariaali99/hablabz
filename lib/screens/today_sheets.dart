// النوافذ السفلية في «يومي»: إكمال الحرق، والتنبيهات، والخطوات، وجلسات اليوم.
import 'package:material_ui/material_ui.dart';

import '../logic/coach.dart';
import '../logic/text.dart';
import '../models/exercise.dart';
import '../services/device.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'workout.dart';

/// كم دقيقة عندك؟ ثم تمارين تناسبها.
class WaysSheet extends StatefulWidget {
  const WaysSheet({super.key});

  @override
  State<WaysSheet> createState() => _WaysSheetState();
}

class _WaysSheetState extends State<WaysSheet> {
  int minutes = 0; // صفر: حتى الهدف

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final coach = store.coach;
    final j = coach.judge();
    if (!j.canSuggest) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(j.title, style: T.h1),
          Text(j.body, style: const TextStyle(color: C.soft)),
          const SizedBox(height: 18),
          BigButton('حسنًا', onTap: () => Navigator.pop(context)),
        ],
      );
    }
    final low = j.verdict == Verdict.low;
    final list = coach.suggestions(minutes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          low ? 'ينقصك ${kcalText(j.missing)}' : 'تمرين يناسب وقتك',
          style: T.h1,
        ),
        Text(
          low
              ? 'باقي ${durationText(store.profile.sleep - coach.now)} على نومك. كم دقيقة عندك؟'
              : 'كم دقيقة عندك؟',
          style: const TextStyle(color: C.soft),
        ),
        const SizedBox(height: 12),
        Segments(
          options: const {0: 'حتى الهدف', 5: '5', 10: '10', 20: '20'},
          value: minutes,
          wideFirst: true,
          onChanged: (v) => setState(() => minutes = v),
        ),
        for (final s in list)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _way(context, s, j, low),
          ),
        if (minutes == 0 && list.any((s) => !s.full))
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Text(
              'نصف ساعة تكفي في الجلسة الواحدة. ولا داعي لتعويض الباقي كله الليلة.',
              style: T.small,
            ),
          ),
      ],
    );
  }

  Widget _way(BuildContext context, Suggestion s, Judgement j, bool low) =>
      Tile(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        onTap: () {
          Navigator.pop(context);
          startWorkout(context, s.session, s.name);
        },
        child: Row(
          children: [
            SizedBox.square(
              dimension: 72,
              child: FigureStill(
                s.figure,
                sex: StoreScope.read(context).profile.sex,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: T.bold),
                  Text(
                    s.full
                        ? (low ? 'يكمل حرق اليوم' : 'يحرق ${kcalText(s.kcal)}')
                        : 'يغطي ${s.kcal} من ${j.missing}',
                    style: T.small,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 58,
              child: Column(
                children: [
                  Text('${s.minutes}', style: T.number(28)),
                  Text(
                    minutesWord(s.minutes),
                    style: T.small.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// ما كان عليه يومك وقت كل تنبيه، ومفتاح تنبيهات الهاتف.
class NotesSheet extends StatelessWidget {
  const NotesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final coach = store.coach;
    final past = store.paused
        ? const <int>[]
        : Coach.reminderTimes(store.profile)
              .where((t) => t <= coach.now)
              .toList()
              .reversed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('تنبيهات اليوم', style: T.h1),
        if (past.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              store.paused ? 'خطتك متوقفة، فلا تنبيهات.' : 'لا تنبيهات بعد.',
              style: const TextStyle(color: C.soft),
            ),
          ),
        for (final t in past)
          Builder(
            builder: (_) {
              final j = coach.judge(t);
              return LineRow(
                title: j.title,
                body: j.body,
                trailing: Text(clockText(t), style: T.small),
              );
            },
          ),
        SwitchRow(
          title: 'تنبيهات الهاتف',
          body: 'ثلاثة على الأكثر: صباحًا، ومنتصف اليوم، ومساءً.',
          value: store.remindersOn,
          onChanged: (v) async {
            final ok = await store.setReminders(v);
            if (v && !ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'اسمح لتطبيق «نوض تحرك» بالتنبيهات من إعدادات الهاتف.',
                  ),
                ),
              );
              Navigator.pop(context);
            }
          },
        ),
        const SizedBox(height: 16),
        coach.judge().canSuggest
            ? BigButton(
                'اعرض الحلول',
                onTap: () {
                  final nav = Navigator.of(context)..pop();
                  openSheet(nav.context, const WaysSheet());
                },
              )
            : BigButton('حسنًا', onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.bold),
                  Text(body, style: T.small),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: C.teal,
              inactiveTrackColor: const Color(0xFFB7C8C1),
              thumbColor: const WidgetStatePropertyAll(Colors.white),
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class StepsSheet extends StatelessWidget {
  const StepsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final day = store.today;
    final on = store.sensor == SensorState.on;
    final missing = store.sensor == SensorState.missing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('عدّاد الخطوات', style: T.h1),
        Text(
          on
              ? 'نقرأ خطواتك من حساس هاتفك، حتى التي مشيتها والتطبيق مغلق.'
              : missing
              ? 'هاتفك بلا حساس خطوات. أضف خطواتك يدويًا.'
              : 'فعّل العدّاد لنحسب خطواتك تلقائيًا، أو أضفها يدويًا.',
          style: const TextStyle(color: C.soft),
        ),
        const SizedBox(height: 14),
        Center(
          child: Column(
            children: [
              Text(grouped(day.steps), style: T.number(76)),
              Text(
                'خطوة من ${grouped(store.coach.stepGoal)} اليوم',
                style: const TextStyle(color: C.soft),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        for (final m in day.manual)
          LineRow(
            title: stepsText(m.count),
            body: 'أضفتها يدويًا، ${clockText(m.at)}',
            trailing: IconTap(
              Icons.delete_outline_rounded,
              'احذف ${stepsText(m.count)}',
              onTap: () => store.deleteManualSteps(m.id),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, n) in const [500, 1000].indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: BigButton(
                  'أضف ${grouped(n)}',
                  look: ButtonLook.quiet,
                  onTap: () => store.addManualSteps(n),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (on || missing)
          BigButton('تم', onTap: () => Navigator.pop(context))
        else ...[
          BigButton(
            'فعّل العدّاد',
            onTap: () => store.connectSensor(ask: true),
          ),
          if (store.sensor == SensorState.denied)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'إن لم يظهر الطلب، فاسمح بإذن النشاط البدني لتطبيق «نوض تحرك» من إعدادات الهاتف.',
                style: T.small,
              ),
            ),
        ],
      ],
    );
  }
}

/// جلسات اليوم، مع حذف ما سُجّل بالخطأ.
class SessionsSheet extends StatelessWidget {
  const SessionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final sessions = store.today.sessions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('تمارين اليوم', style: T.h1),
        if (sessions.isEmpty)
          const Text('لا تمارين بعد.', style: TextStyle(color: C.soft)),
        for (final s in sessions)
          LineRow(
            title: s.name,
            body:
                '${clockText(s.at)}، ${minutesText(s.seconds < 60 ? 1 : s.seconds / 60)}، ${kcalText(s.kcal)}',
            trailing: IconTap(
              Icons.delete_outline_rounded,
              'احذف ${s.name}',
              onTap: () => store.deleteSession(s.id),
            ),
          ),
        const SizedBox(height: 18),
        BigButton(
          'أضف تمرينًا',
          onTap: () {
            Navigator.pop(context);
            store.openTab(1);
          },
        ),
      ],
    );
  }
}

/// اسم الجلسة: اسم التمرين إن كان واحدًا.
String sessionName(Iterable<String> ids) =>
    ids.toSet().length == 1 ? exerciseById(ids.first).name : 'جلسة منزلية';

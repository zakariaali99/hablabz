// الخطة المحسوبة من البيانات، قبل الدخول إلى التطبيق.
import 'package:material_ui/material_ui.dart';

import '../logic/burn.dart';
import '../logic/text.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';
import 'welcome.dart';

class ReadyScreen extends StatefulWidget {
  const ReadyScreen({super.key});

  @override
  State<ReadyScreen> createState() => _ReadyScreenState();
}

class _ReadyScreenState extends State<ReadyScreen> {
  bool _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    final store = StoreScope.read(context);
    // إذنان متتاليان. الرفض لا يمنع استعمال التطبيق.
    await store.connectSensor(ask: true);
    await store.setReminders(true);
    store.finishSetup();
    if (!mounted) return;
    await Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Shell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = StoreScope.of(context).profile;
    final total = baseTarget(p);
    final steps = stepsBurn(p, baseSteps(p)).round();

    Widget line(String title, String body, int value, {bool last = false}) =>
        LineRow(
          title: title,
          body: body,
          softColor: C.onStage,
          divider: last ? Colors.transparent : C.stageLine,
          trailing: Text(grouped(value), style: T.number(26)),
        );

    return StagePage(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.translate(
            offset: const Offset(12, 0),
            child: const BackTap(),
          ),
          Expanded(
            child: ListView(
              children: [
                const Text('هذه خطتك اليومية', style: T.h1),
                const Text(
                  'محسوبة من بياناتك، وتتغير إذا غيّرتها.',
                  style: TextStyle(color: C.onStage),
                ),
                const SizedBox(height: 18),
                Text.rich(
                  TextSpan(
                    text: '$total',
                    style: T.number(84),
                    children: const [
                      TextSpan(
                        text: ' سعرة',
                        style: TextStyle(
                          fontSize: 17,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text('تحرقها بالحركة كل يوم، موزعة هكذا:'),
                const SizedBox(height: 12),
                line('الخطوات', stepsText(baseSteps(p)), steps),
                line('التمارين', minutesText(p.goal.minutes), total - steps),
                line(
                  'جسمك في الراحة',
                  'يحرقها وحده للتنفس وبقية وظائفه',
                  restingBurn(p).round(),
                  last: true,
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'سنطلب إذن عدّ الخطوات وإذن التنبيهات، ويمكنك رفض أي منهما.',
              style: TextStyle(color: C.onStage, fontSize: 14),
            ),
          ),
          BigButton(
            'افتح يومي',
            look: ButtonLook.amber,
            onTap: _busy ? null : _open,
          ),
        ],
      ),
    );
  }
}

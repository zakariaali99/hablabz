// «بياناتي»: تعديل البيانات، وشرح طريقة الحساب ومصادرها.
import 'package:material_ui/material_ui.dart';

import '../logic/burn.dart';
import '../logic/text.dart';
import '../models/profile.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'setup.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = StoreScope.of(context).profile;
    final bmi = p.bmi;
    final rows = [
      ('الجنس والعمر', '${p.sex == Sex.male ? 'ذكر' : 'أنثى'}، ${p.age} سنة'),
      ('الطول والوزن', '${p.height} سم، ${trimNumber(p.weight)} كغم'),
      ('ساعات يومي', '${clockText(p.wake)} إلى ${clockText(p.sleep)}'),
      ('الهدف', p.goal.title),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
          children: [
            Row(
              children: [
                Transform.translate(
                  offset: const Offset(12, 0),
                  child: const BackTap(),
                ),
                const Text('بياناتي', style: T.h1),
              ],
            ),
            for (final (i, r) in rows.indexed)
              LineRow(
                title: r.$1,
                body: r.$2,
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 17),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SetupScreen(step: i, editing: true),
                  ),
                ),
              ),
            LineRow(
              title: 'مؤشر كتلة الجسم',
              body:
                  '${bmi < 18.5
                      ? 'أقل من المعدل'
                      : bmi < 25
                      ? 'ضمن المعدل'
                      : bmi < 30
                      ? 'أعلى من المعدل'
                      : 'مرتفع'}، وهو مؤشر عام لا تشخيص.',
              trailing: Text(bmi.toStringAsFixed(1), style: T.number(26)),
            ),
            const SizedBox(height: 22),
            const Text('كيف نحسب أرقامك', style: T.h2),
            _Explain(
              'حرق الجسم في الراحة: ${grouped(restingBurn(p))}',
              'معادلة ميفلين وسانت جيور، من الوزن والطول والعمر والجنس.',
              'pubmed.ncbi.nlm.nih.gov/2305711',
            ),
            _Explain(
              'هدف الخطوات: ${grouped(baseSteps(p))}',
              'مبني على تحليل لـ15 دراسة ربط الخطوات اليومية بصحة أفضل. ويُحسب حرقها من وزنك وطول خطوتك التقديري.',
              'pubmed.ncbi.nlm.nih.gov/35247352',
            ),
            const _Explain(
              'حرق التمارين',
              'لكل تمرين شدة معروفة في مرجع الأنشطة البدنية لعام 2024، نضربها في وزنك ومدتك بعد طرح حرق الراحة.',
              'pacompendium.com',
            ),
            const _Explain(
              'ما هو تقدير منّا',
              'طول الخطوة، وتغيير الهدف حسب حالة جسمك، وتوزيع العضلات على التمارين. هذه الثلاثة لا تستند إلى دراسة.',
              null,
            ),
            const SizedBox(height: 14),
            const Text(
              'الأرقام تقديرية ولا تغني عن الطبيب إن كانت لديك حالة صحية.',
              style: T.small,
            ),
          ],
        ),
      ),
    );
  }
}

class _Explain extends StatelessWidget {
  const _Explain(this.title, this.body, this.source);
  final String title;
  final String body;
  final String? source;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(title, style: T.bold),
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: 14),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    iconColor: C.teal,
    collapsedIconColor: C.teal,
    shape: const Border(bottom: BorderSide(color: C.line)),
    collapsedShape: const Border(bottom: BorderSide(color: C.line)),
    children: [
      Text(body, style: T.soft),
      if (source != null)
        Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(source!, style: T.soft.copyWith(color: C.teal)),
        ),
    ],
  );
}

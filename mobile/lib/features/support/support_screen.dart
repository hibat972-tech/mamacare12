import 'package:flutter/material.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(title: Text(S.pick(['الدعم والمساعدة', 'Support and help']))),
    body: PageBackground(variant: 4, child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(padding: const EdgeInsets.all(24), children: [
        SectionCard(icon: '💜', title: S.pick(['لستِ وحدك', 'You are not alone']), child: Text(S.pick([
          'يمكنك التواصل مع شخص موثوق أو فريق الرعاية الصحية. اطلبي الدعم عندما تحتاجينه، ولا يلزمك انتظار تقييم التطبيق.',
          'You can reach out to someone you trust or your healthcare team. Ask for support when you need it; you do not need to wait for an app check-in.'
        ]))),
        SectionCard(icon: '🤝', title: S.pick(['إذا احتجتِ مساعدة عاجلة', 'If you need urgent help']), child: Text(S.t('checkinDisclaimer'))),
        SectionCard(icon: 'ℹ️', title: S.pick(['حدود التطبيق', 'App limitations']), child: Text(S.pick([
          'هذه النسخة للتجربة ببيانات وهمية فقط. لا يوجد مختص يراقب التقييمات أو رسائل المجتمع لحظة بلحظة. مسار الاستبيان السريري غير معتمد للاستخدام الفعلي بعد.',
          'This version is for fictional testing only. No clinician monitors check-ins or community messages in real time. The clinical questionnaire pathway has not been approved for real use.'
        ]))),
      ]),
    ))),
  );
}

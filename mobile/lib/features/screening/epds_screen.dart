import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import 'epds_content.dart';
import 'epds_service.dart';
import 'safety_card.dart';

/// The 10-question well-being questionnaire. It is a screening tool, not a diagnosis.
/// If the result triggers safety mode, the safety screen replaces this page.
class EpdsScreen extends StatefulWidget {
  const EpdsScreen({super.key});

  @override
  State<EpdsScreen> createState() => _EpdsScreenState();
}

class _EpdsScreenState extends State<EpdsScreen> {
  final _service = EpdsService();
  final List<int?> _choices = List<int?>.filled(10, null);
  bool _sending = false;
  String? _error;
  bool _done = false;

  bool get _complete => !_choices.any((c) => c == null);

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await _service.submit(epdsScores(_choices));
      if (!mounted) return;
      if (result['safety_mode'] == true) {
        await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => SafetyScreen(safety: result['safety'] as Map<String, dynamic>?),
        ));
        return;
      }
      setState(() {
        _sending = false;
        _done = true;
      });
    } on EpdsException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.code == 'network'
            ? S.t('errApiNetwork')
            : (e.code == 'auth' ? S.t('errApiAuth') : S.t('errApiServer'));
      });
    }
  }

  Widget _question(EpdsQuestion q) {
    final direction = S.isAr ? TextDirection.rtl : TextDirection.ltr;
    final options = S.isAr ? q.optionsAr : q.optionsEn;
    return SectionCard(
      title: '${q.number}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(S.isAr ? q.textAr : q.textEn, textDirection: direction, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < options.length; i++)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(_choices[q.number - 1] == i ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: Theme.of(context).colorScheme.primary),
              title: Text(options[i], textDirection: direction),
              onTap: _sending || _done ? null : () => setState(() => _choices[q.number - 1] = i),
            ),
        ],
      ),
    );
  }

  List<Widget> _content() {
    if (_done) {
      return [
        SectionCard(
          icon: '🌷',
          title: S.pick(['شكرًا لك', 'Thank you']),
          child: Text(S.pick([
            'تم حفظ إجاباتك. هذا الاستبيان ليس تشخيصًا. إذا كنتِ قلقة بشأن شعورك، تحدّثي مع طبيبك.',
            'Your answers are saved. This questionnaire is not a diagnosis. If you are worried about how you feel, talk to your doctor.'
          ])),
        ),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(S.pick(['رجوع', 'Back']))),
      ];
    }
    return [
      if (epdsTextIsPlaceholder)
        SectionCard(
          icon: '🚧',
          child: Text(S.pick([
            'نسخة مسودة: نص الأسئلة الرسمي بالعربية قيد الاعتماد، والنص الظاهر مؤقت.',
            'Draft version: the official question text is pending approval, so the text shown is temporary.'
          ])),
        ),
      SectionCard(
        child: Text(S.pick([
          'اختاري الإجابة الأقرب لما شعرتِ به خلال الأيام السبعة الماضية. هذا الاستبيان ليس تشخيصًا.',
          'Choose the answer closest to how you have felt in the past 7 days. This questionnaire is not a diagnosis.'
        ])),
      ),
      for (final q in epdsQuestions) _question(q),
      if (_error != null) SectionCard(child: Text(_error!)),
      FilledButton(
        onPressed: _complete && !_sending ? _submit : null,
        child: _sending
            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(S.pick(['إرسال', 'Submit'])),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(S.pick(['استبيان العافية', 'Well-being questionnaire']))),
      body: PageBackground(
        variant: 5,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                PageHeader(art: ArtKind.tips, title: S.pick(['استبيان العافية', 'Well-being questionnaire']), subtitle: S.pick(['10 أسئلة قصيرة', '10 short questions'])),
                ..._content(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

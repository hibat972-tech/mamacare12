import 'package:flutter/material.dart';

import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';

/// The safety message. The text comes from the backend (draft wording, to be reviewed by a specialist);
/// the fixed text below is only used if the backend did not send one.
class SafetyCard extends StatelessWidget {
  const SafetyCard({super.key, this.safety});

  final Map<String, dynamic>? safety;

  @override
  Widget build(BuildContext context) {
    final title = (safety?['title'] as String?) ?? S.pick(['نحن بجانبك', 'We are with you']);
    final body = (safety?['body'] as String?) ??
        S.pick([
          'من فضلك تحدّثي اليوم مع طبيبك أو مع شخص تثقين به. وإذا شعرتِ أنك قد تؤذين نفسك أو أنك في خطر الآن، فاتصلي بالطوارئ فورًا.',
          'Please talk today with your doctor or with someone you trust. If you feel you might hurt yourself or you are in danger right now, call emergency services immediately.'
        ]);
    final note = (safety?['note'] as String?) ??
        S.pick(['هذا التطبيق لا يشخّص أي حالة، وليس بديلًا عن الطبيب.', 'This application does not diagnose any condition and does not replace a doctor.']);
    final direction = S.isAr ? TextDirection.rtl : TextDirection.ltr;
    return SectionCard(
      icon: '💜',
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: double.infinity, child: Text(body, textDirection: direction, style: Theme.of(context).textTheme.bodyLarge)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: Text(note, textDirection: direction, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// Full page shown right after a questionnaire that triggered safety mode.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key, this.safety});

  final Map<String, dynamic>? safety;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(S.pick(['نحن بجانبك', 'We are with you']))),
      body: PageBackground(
        variant: 5,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 56),
                SafetyCard(safety: safety),
                FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(S.pick(['رجوع', 'Back']))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

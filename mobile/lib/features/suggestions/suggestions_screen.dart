import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import '../checkin/checkin_screen.dart';
import '../screening/safety_card.dart';
import 'feedback_row.dart';
import 'suggestions_service.dart';

/// Today's suggestions, ranked by the configured demo engine.
class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  final _service = SuggestionsService();
  late Future<Map<String, dynamic>> _future = _service.loadToday();

  void _reload() {
    setState(() {
      _future = _service.loadToday();
    });
  }

  static const _icons = {
    'rest': '🛋️',
    'social': '🤝',
    'emotional': '💜',
    'educational': '📖',
  };

  static const _categoryNames = {
    'rest': ['راحة', 'Rest'],
    'social': ['تواصل', 'Connection'],
    'emotional': ['دعم نفسي', 'Emotional support'],
    'educational': ['معلومة', 'Information'],
  };

  Widget _message(String text, {String? buttonText, VoidCallback? onPressed}) {
    return SectionCard(
      icon: '💬',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (buttonText != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onPressed, child: Text(buttonText)),
          ],
        ],
      ),
    );
  }

  Widget _recommendationCard(Map<String, dynamic> r) {
    final category = '${r['category']}';
    final name = _categoryNames[category];
    final title = (r['title'] as String?)?.trim() ?? '';
    final informational = r['recommendation_type'] == 'informational' ||
        (r['recommendation_type'] == null && category == 'educational');
    return SectionCard(
      icon: _icons[category] ?? '💡',
      title: name == null ? category : S.pick(name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Localized content from the API; evidence metadata remains internal.
          if (title.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: Text(
                title,
                textDirection: S.isAr ? TextDirection.rtl : TextDirection.ltr,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: Text(
              '${r['content'] ?? ''}',
              textDirection: S.isAr ? TextDirection.rtl : TextDirection.ltr,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (r['reason'] != null) ...[
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: Text(
                '${S.t('whyPrefix')}${r['reason']}',
                textDirection: S.isAr ? TextDirection.rtl : TextDirection.ltr,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          if (r['duration_minutes'] != null)
            Text(S.pick(['المدة التقريبية: ${r['duration_minutes']} دقيقة', 'Approx. ${r['duration_minutes']} min']), style: Theme.of(context).textTheme.bodySmall),
          for (final reason in (r['explanations'] as List? ?? []))
            Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $reason', style: Theme.of(context).textTheme.bodySmall)),
          if (r['history_id'] != null)
            FeedbackRow(
              key: ValueKey(r['history_id']),
              isInformational: informational,
              historyId: (r['history_id'] as num).toInt(),
              initialHelpful: ((r['feedback'] as Map?)?['helpful'] as num?)?.toInt(),
              initialTried: (r['feedback'] as Map?)?['tried'] as bool?,
              initialSuitable: (r['feedback'] as Map?)?['suitable'] as bool?,
              onTriedChanged: (value) => setState(() {
                final values = Map<String, dynamic>.from((r['feedback'] as Map?) ?? {});
                values['tried'] = value;
                r['feedback'] = values;
              }),
            ),
        ],
      ),
    );
  }

  List<Widget> _body(AsyncSnapshot<Map<String, dynamic>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const [Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))];
    }
    if (snapshot.hasError) {
      final err = snapshot.error;
      final code = err is SuggestionsException ? err.code : 'server';
      final text = code == 'network'
          ? S.t('errApiNetwork')
          : (code == 'auth' ? S.t('errApiAuth') : S.t('errApiServer'));
      return [_message(text, buttonText: S.t('retry'), onPressed: _reload)];
    }
    final data = snapshot.data!;
    // After a questionnaire that triggered safety mode, the backend sends no ordinary suggestions.
    if (data['safety_mode'] == true) {
      return [SafetyCard(safety: data['safety'] as Map<String, dynamic>?)];
    }
    final summary = (data['summary'] as Map?) ?? {};
    final recs = ((data['recommendations'] as List?) ?? []).cast<Map<String, dynamic>>();
    if (summary.isEmpty) {
      return [
        _message(S.t('noCheckinYet'),
            buttonText: S.t('dailyCheckin'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const CheckinScreen()))
                .then((_) => _reload())),
      ];
    }
    if (recs.isEmpty) {
      return [_message(S.t('noSuggestionsNow'))];
    }
    final completed = recs.where((r) => (r['feedback'] as Map?)?['tried'] == true).length;
    return [
      SectionCard(icon: '🌷', title: S.pick(['خطتك اليوم', 'Your plan today']),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(S.pick(['اختاري ما يناسبك دون ضغط. يمكنك وضع علامة على ما قرأتِه أو جرّبتِه.', 'Choose what suits you without pressure. Mark the ideas you read or try.'])),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: completed / recs.length),
          const SizedBox(height: 4),
          Text(S.pick(['$completed من ${recs.length}', '$completed of ${recs.length}'])),
          TextButton(onPressed: _reload, child: Text(S.pick(['تحديث الخطة', 'Refresh plan']))),
        ])),
      for (final r in recs) _recommendationCard(r),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(S.t('todaySuggestions'))),
      body: PageBackground(
        variant: 5,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                PageHeader(art: ArtKind.tips, title: S.t('todaySuggestions'), subtitle: S.t('suggestionsSub')),
                FutureBuilder<Map<String, dynamic>>(
                  future: _future,
                  builder: (context, snapshot) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _body(snapshot),
                  ),
                ),
                Text(S.t('suggestionsDraft'), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

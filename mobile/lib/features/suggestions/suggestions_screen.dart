import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import '../checkin/checkin_screen.dart';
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
    final titleAr = (r['title_ar'] as String?)?.trim() ?? '';
    final informational = r['recommendation_type'] == 'informational' ||
        (r['recommendation_type'] == null && category == 'educational');
    return SectionCard(
      icon: _icons[category] ?? '💡',
      title: name == null ? category : S.pick(name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Arabic catalogue content. Evidence/source fields are intentionally not shown.
          if (titleAr.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: Text(
                titleAr,
                textDirection: TextDirection.rtl,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: Text(
              '${r['content_ar']}',
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (r['reason'] != null) ...[
            const SizedBox(height: 8),
            if (!S.isAr) Text(S.t('whyLabel'), style: Theme.of(context).textTheme.bodySmall),
            SizedBox(
              width: double.infinity,
              child: Text(
                S.isAr ? '${S.t('whyPrefix')}${r['reason']}' : '${r['reason']}',
                textDirection: TextDirection.rtl,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          if (r['history_id'] != null)
            FeedbackRow(
              key: ValueKey(r['history_id']),
              isInformational: informational,
              historyId: (r['history_id'] as num).toInt(),
              initialHelpful: ((r['feedback'] as Map?)?['helpful'] as num?)?.toInt(),
              initialTried: (r['feedback'] as Map?)?['tried'] as bool?,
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
    return [for (final r in recs) _recommendationCard(r)];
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
                if (!S.isAr)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(S.t('arabicOnlyNote'), style: Theme.of(context).textTheme.bodySmall),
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

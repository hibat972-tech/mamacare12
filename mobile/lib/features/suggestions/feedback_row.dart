import 'package:flutter/material.dart';

import '../../core/strings.dart';
import 'suggestions_service.dart';

/// "Was this helpful?": one to five stars and an "I tried it" switch for one suggestion.
/// Every tap is saved at once, so the mother can change her answer later.
class FeedbackRow extends StatefulWidget {
  const FeedbackRow({super.key, required this.historyId, this.initialHelpful, this.initialTried, this.isInformational = false});

  final int historyId;
  final int? initialHelpful;
  final bool? initialTried;
  final bool isInformational;

  @override
  State<FeedbackRow> createState() => _FeedbackRowState();
}

class _FeedbackRowState extends State<FeedbackRow> {
  final _service = SuggestionsService();
  late int? _helpful = widget.initialHelpful;
  late bool _tried = widget.initialTried ?? false;
  bool _busy = false;
  String? _status;

  Future<void> _send({int? helpful, bool? tried}) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await _service.sendFeedback(historyId: widget.historyId, helpful: helpful, tried: tried);
      if (mounted) {
        setState(() {
          if (helpful != null) _helpful = helpful;
          if (tried != null) _tried = tried;
          _status = S.t('feedbackThanks');
        });
      }
    } catch (_) {
      if (mounted) setState(() => _status = S.t('feedbackError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Text(S.t(widget.isInformational ? 'informationFeedbackQuestion' : 'feedbackQuestion'), style: Theme.of(context).textTheme.bodySmall),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _busy ? null : () => _send(helpful: i),
                icon: Icon(
                  (_helpful ?? 0) >= i ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: const Color(0xFFFFB300),
                ),
              ),
          ],
        ),
        FilterChip(
          label: Text(S.t(widget.isInformational ? 'readIt' : 'triedIt')),
          selected: _tried,
          onSelected: _busy ? null : (on) => _send(tried: on),
        ),
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(_status!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

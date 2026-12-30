import 'package:flutter/material.dart';

import '../../core/strings.dart';
import 'suggestions_service.dart';

/// "Was this helpful?": one to five stars and an "I tried it" switch for one suggestion.
/// Every tap is saved at once, so the mother can change her answer later.
class FeedbackRow extends StatefulWidget {
  const FeedbackRow({super.key, required this.historyId, this.initialHelpful, this.initialTried, this.initialSuitable, this.onTriedChanged, this.isInformational = false});

  final int historyId;
  final int? initialHelpful;
  final bool? initialTried;
  final bool? initialSuitable;
  final ValueChanged<bool>? onTriedChanged;
  final bool isInformational;

  @override
  State<FeedbackRow> createState() => _FeedbackRowState();
}

class _FeedbackRowState extends State<FeedbackRow> {
  final _service = SuggestionsService();
  late int? _helpful = widget.initialHelpful;
  late bool _tried = widget.initialTried ?? false;
  late bool? _suitable = widget.initialSuitable;
  bool _busy = false;
  String? _status;

  Future<void> _send({int? helpful, bool? tried, bool? suitable}) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await _service.sendFeedback(historyId: widget.historyId, helpful: helpful, tried: tried, suitable: suitable);
      if (mounted) {
        setState(() {
          if (helpful != null) _helpful = helpful;
          if (tried != null) _tried = tried;
          if (suitable != null) _suitable = suitable;
          _status = S.t('feedbackThanks');
        });
        if (tried != null) widget.onTriedChanged?.call(tried);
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
        Text(S.pick(['هل ناسب ظروفك اليوم؟', 'Did it fit your situation today?']), style: Theme.of(context).textTheme.bodySmall),
        Wrap(spacing: 8, children: [
          for (final v in [true, false])
            ChoiceChip(label: Text(S.t(v ? 'yes' : 'no')), selected: _suitable == v,
              onSelected: _busy ? null : (on) { if (on) _send(suitable: v); }),
        ]),
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(_status!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

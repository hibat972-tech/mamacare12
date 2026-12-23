import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';

/// Shared community with immediate publishing in the fictional demo.
/// Reporting, deleting, and moderation remain available.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    this.parentId,
    this.threadBody,
  });

  final int? parentId;
  final String? threadBody;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _input = TextEditingController();
  final List<Map<String, dynamic>> _posts = [];

  bool _loading = true;
  bool _busy = false;
  bool _more = false;
  String? _error;

  SupabaseClient get _db => Supabase.instance.client;

  String _t(String ar, String en) => S.pick([ar, en]);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load({bool older = false}) async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final rows = await _db.rpc(
        'demo_community_feed',
        params: {
          'p_parent': widget.parentId,
          'p_before': older && _posts.isNotEmpty
              ? _posts.last['post_id']
              : null,
        },
      );

      if (!mounted) return;

      final data = List<Map<String, dynamic>>.from(rows as List);

      setState(() {
        if (!older) _posts.clear();
        _posts.addAll(data);
        _more = data.length == 40;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = _t(
            'تعذر تحميل المجتمع.',
            'Could not load the community.',
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _publish() async {
    final body = _input.text.trim();

    if (body.isEmpty || body.length > 600 || _busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _db.rpc(
        'demo_community_publish',
        params: {
          'p_body': body,
          'p_parent': widget.parentId,
        },
      );

      if (!mounted) return;

      _input.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'تم نشر رسالتك بنجاح.',
              'Published successfully.',
            ),
          ),
        ),
      );

      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = _t(
            'تعذر النشر. لا تضعي روابط أو بيانات اتصال، وحاولي لاحقاً.',
            'Could not publish. Avoid links or contact details and try again later.',
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _delete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _t('حذف المنشور؟', 'Delete this message?'),
        ),
        content: Text(
          _t(
            'حذف المنشور الرئيسي يحذف الردود المتصلة به أيضاً.',
            'Deleting a main post also removes its replies.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t('إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t('حذف', 'Delete')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _db.rpc(
        'demo_community_delete',
        params: {'p_post': id},
      );

      await _load();
    } catch (_) {
      if (mounted) {
        setState(() => _error = S.t('genericError'));
      }
    }
  }

  Future<void> _report(int id) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(_t('سبب الإبلاغ', 'Reason for report')),
        children: [
          for (final entry in const {
            'privacy': ['خصوصية', 'Privacy'],
            'unsafe': ['محتوى غير آمن', 'Unsafe content'],
            'harassment': ['إساءة', 'Harassment'],
            'spam': ['إزعاج', 'Spam'],
            'other': ['آخر', 'Other'],
          }.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, entry.key),
              child: Text(S.pick(entry.value)),
            ),
        ],
      ),
    );

    if (reason == null || !mounted) return;

    try {
      await _db.rpc(
        'demo_community_report',
        params: {
          'p_post': id,
          'p_reason': reason,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'تم الإبلاغ وإخفاء الرسالة عنك.',
              'Reported and hidden from your feed.',
            ),
          ),
        ),
      );

      await _load();
    } catch (_) {
      if (mounted) {
        setState(() => _error = S.t('genericError'));
      }
    }
  }

  String _status(String value) {
    switch (value) {
      case 'pending':
        return _t('بانتظار المراجعة', 'Pending review');

      case 'rejected':
        return _t('لم تتم الموافقة', 'Not approved');

      case 'hidden':
        return _t('مخفي', 'Hidden');

      default:
        return '';
    }
  }

  Widget _card(Map<String, dynamic> row) {
    final mine = row['is_mine'] == true;
    final id = (row['post_id'] as num).toInt();
    final status = '${row['status']}';

    return SectionCard(
      icon: '🌷',
      title: mine
          ? _t('أنتِ', 'You')
          : _t('أم من المجتمع', 'Community mother'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${row['body']}'),

          if (status != 'approved')
            Text(
              _status(status),
              style: Theme.of(context).textTheme.bodySmall,
            ),

          Wrap(
            spacing: 4,
            children: [
              if (widget.parentId == null && status == 'approved')
                TextButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(
                    '${row['reply_count']} ${_t('ردود', 'replies')}',
                  ),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CommunityScreen(
                          parentId: id,
                          threadBody: row['body'] as String,
                        ),
                      ),
                    );

                    if (mounted) _load();
                  },
                ),

              if (mine)
                TextButton(
                  onPressed: () => _delete(id),
                  child: Text(_t('حذف', 'Delete')),
                ),

              if (!mine && status == 'approved')
                TextButton(
                  onPressed: () => _report(id),
                  child: Text(_t('إبلاغ', 'Report')),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBodyBehindAppBar: true,

        appBar: AppBar(
          title: Text(
            widget.parentId == null
                ? _t('مجتمع الأمهات', 'Mothers community')
                : _t('النقاش', 'Discussion'),
          ),
          actions: [
            IconButton(
              onPressed: _loading || _busy ? null : () => _load(),
              icon: const Icon(Icons.refresh),
              tooltip: S.t('retry'),
            ),
          ],
        ),

        body: PageBackground(
          variant: 3,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  SectionCard(
                    icon: '🤝',
                    title: _t(
                      'مساحة مشتركة لجميع الأمهات',
                      'One shared space for mothers',
                    ),
                    child: Text(
                      _t(
                        'نسخة تجريبية. شاركي التشجيع والتجارب الخيالية باحترام. '
                            'تُنشر الرسائل مباشرة. حفاظاً على الخصوصية، لا تشاركي '
                            'بيانات شخصية أو معلومات صحية حقيقية أو نصائح طبية.',
                        'Fictional demo. Share encouragement and fictional experiences respectfully. '
                            'Messages are published immediately. Do not share personal details, '
                            'real health information, or medical advice.',
                      ),
                    ),
                  ),

                  if (widget.threadBody != null)
                    SectionCard(
                      icon: '💬',
                      child: Text(widget.threadBody!),
                    ),

                  TextField(
                    controller: _input,
                    enabled: !_busy,
                    maxLength: 600,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: widget.parentId == null
                          ? _t('شاركي رسالة', 'Share a message')
                          : _t('اكتبي رداً', 'Write a reply'),
                    ),
                  ),

                  FilledButton.icon(
                    onPressed: _busy ? null : _publish,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(
                      _busy
                          ? S.t('saving')
                          : widget.parentId == null
                              ? _t('نشر', 'Publish')
                              : _t('إرسال الرد', 'Send reply'),
                    ),
                  ),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),

                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),

                  if (!_loading && _posts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _t(
                          'لا توجد رسائل متاحة بعد.',
                          'No messages available yet.',
                        ),
                      ),
                    ),

                  for (final row in _posts) _card(row),

                  if (_more)
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => _load(older: true),
                      child: Text(_t('المزيد', 'Load more')),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}
import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/profile_options.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import 'profile_service.dart';

/// Mother profile form (first-time onboarding and later editing).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.initial, required this.onSaved});

  final Map<String, dynamic>? initial;
  final VoidCallback onSaved;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = ProfileService();
  int? _year;
  int? _month;
  int? _day;
  String? _deliveryType;
  bool? _firstChild;
  String? _feedingType;
  String? _supportLevel;
  final Set<String> _topics = {};
  bool _consent = false;
  bool _research = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p != null) {
      final d = p['delivery_date'];
      final date = d is String ? DateTime.tryParse(d) : null;
      if (date != null) {
        _year = date.year;
        _month = date.month;
        _day = date.day;
      }
      _deliveryType = p['delivery_type'] as String?;
      _firstChild = p['first_child'] as bool?;
      _feedingType = p['feeding_type'] as String?;
      _supportLevel = p['support_level'] as String?;
      final topics = p['support_topics'];
      if (topics is List) _topics.addAll(topics.map((e) => e.toString()));
      _consent = p['consent_version'] != null;
      _research = p['demo_research_opt_in'] == true;
    }
  }

  /// The chosen date, or null if incomplete, impossible (31 February) or in the future.
  DateTime? _chosenDate() {
    if (_year == null || _month == null || _day == null) return null;
    final date = DateTime(_year!, _month!, _day!);
    if (date.month != _month || date.day != _day) return null; // e.g. 31 February
    if (date.isAfter(DateTime.now())) return null; // policy to be confirmed by the team
    return date;
  }

  String _dateText(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    final date = _chosenDate();
    if (date == null) {
      setState(() => _error = S.t('errDate'));
      return;
    }
    if (_supportLevel == null) {
      setState(() => _error = S.t('errSupportLevel'));
      return;
    }
    if (_topics.isEmpty) {
      setState(() => _error = S.t('errTopics'));
      return;
    }
    if (!_consent) {
      setState(() => _error = S.t('errConsent'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _service.save({
        'delivery_date': _dateText(date),
        'delivery_type': _deliveryType,
        'first_child': _firstChild,
        'feeding_type': _feedingType,
        'support_level': _supportLevel,
        'support_topics': _topics.toList(),
        'demo_research_opt_in': _research,
        'consent_version': consentVersion,
        'consent_at': DateTime.now().toUtc().toIso8601String(),
      });
      widget.onSaved();
      if (mounted && widget.initial != null) Navigator.of(context).maybePop();
    } catch (e) {
      // The real reason is shown so that problems can be diagnosed during development.
      if (mounted) setState(() => _error = '${S.t('saveFailed')}$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      );

  /// One choice out of several (tap again to clear an optional choice).
  Widget _singleChoice(Map<String, List<String>> options, String? value, void Function(String?) onChanged,
      {bool clearable = true}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options.entries)
          ChoiceChip(
            label: Text(S.pick(e.value)),
            selected: value == e.key,
            onSelected: (on) => onChanged(on ? e.key : (clearable ? null : value)),
          ),
      ],
    );
  }

  Widget _dateRow() {
    final nowYear = DateTime.now().year;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownButton<int>(
          hint: Text(S.t('year')),
          value: _year,
          items: [
            for (var y = nowYear; y >= nowYear - 2; y--) DropdownMenuItem(value: y, child: Text('$y')),
          ],
          onChanged: _busy ? null : (v) => setState(() => _year = v),
        ),
        DropdownButton<int>(
          hint: Text(S.t('month')),
          value: _month,
          items: [
            for (var m = 1; m <= 12; m++)
              DropdownMenuItem(value: m, child: Text('$m - ${S.pick(S.months[m - 1])}')),
          ],
          onChanged: _busy ? null : (v) => setState(() => _month = v),
        ),
        DropdownButton<int>(
          hint: Text(S.t('day')),
          value: _day,
          items: [
            for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('$d')),
          ],
          onChanged: _busy ? null : (v) => setState(() => _day = v),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(editing ? S.t('editProfile') : S.t('profile'))),
      body: PageBackground(
        variant: 2,
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              PageHeader(art: ArtKind.profile, title: S.t('profile'), subtitle: S.t('profileIntro')),
              SectionCard(
                icon: '🍼',
                title: S.t('cardBirth'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('deliveryDate'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    _dateRow(),
                    _section(S.t('deliveryType')),
                    _singleChoice(deliveryTypes, _deliveryType, (v) => setState(() => _deliveryType = v)),
                  ],
                ),
              ),
              SectionCard(
                icon: '👶',
                title: S.t('cardBaby'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('firstChild'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(S.t('yes')),
                          selected: _firstChild == true,
                          onSelected: (on) => setState(() => _firstChild = on ? true : null),
                        ),
                        ChoiceChip(
                          label: Text(S.t('no')),
                          selected: _firstChild == false,
                          onSelected: (on) => setState(() => _firstChild = on ? false : null),
                        ),
                      ],
                    ),
                    _section(S.t('feeding')),
                    _singleChoice(feedingTypes, _feedingType, (v) => setState(() => _feedingType = v)),
                  ],
                ),
              ),
              SectionCard(
                icon: '🤝',
                title: S.t('cardSupport'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('supportLevel'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _singleChoice(supportLevels, _supportLevel, (v) => setState(() => _supportLevel = v),
                        clearable: false),
                    _section(S.t('supportTopics')),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final e in supportTopics.entries)
                          FilterChip(
                            label: Text(S.pick(e.value)),
                            selected: _topics.contains(e.key),
                            onSelected: (on) => setState(() {
                              if (on) {
                                _topics.add(e.key);
                              } else {
                                _topics.remove(e.key);
                              }
                            }),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _consent,
                onChanged: _busy ? null : (v) => setState(() => _consent = v ?? false),
                title: Text(S.t('consent')),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              CheckboxListTile(
                value: _research,
                onChanged: _busy ? null : (v) => setState(() => _research = v ?? false),
                title: Text(S.pick(['اختياري: أسمح باستخدام تقييماتي الوهمية وخصائص الاقتراحات في تجربة تدريب الموديل. إلغاء الاختيار يمنع تصدير بياناتي لاحقاً.', 'Optional: allow fictional ratings and suggestion features for model experiments. Unchecking prevents future exports.'])),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? S.t('saving') : S.t('save')),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/profile_options.dart';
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
  DateTime? _deliveryDate;
  String? _deliveryType;
  bool? _firstChild;
  String? _feedingType;
  String? _supportLevel;
  final Set<String> _topics = {};
  bool _consent = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p != null) {
      final d = p['delivery_date'];
      if (d is String) _deliveryDate = DateTime.tryParse(d);
      _deliveryType = p['delivery_type'] as String?;
      _firstChild = p['first_child'] as bool?;
      _feedingType = p['feeding_type'] as String?;
      _supportLevel = p['support_level'] as String?;
      final topics = p['support_topics'];
      if (topics is List) _topics.addAll(topics.map((e) => e.toString()));
      _consent = p['consent_version'] != null;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? now,
      firstDate: DateTime(now.year - 2, now.month, now.day),
      lastDate: now, // future dates are not accepted (policy to be confirmed by the team)
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  String _dateText(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (_deliveryDate == null) {
      setState(() => _error = 'اختاري تاريخ الولادة.');
      return;
    }
    if (_supportLevel == null) {
      setState(() => _error = 'اختاري مدى توفر الدعم حولك.');
      return;
    }
    if (_topics.isEmpty) {
      setState(() => _error = 'اختاري موضوعًا واحدًا على الأقل تحتاجين دعمًا فيه.');
      return;
    }
    if (!_consent) {
      setState(() => _error = 'يلزم الموافقة للمتابعة.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _service.save({
        'delivery_date': _dateText(_deliveryDate!),
        'delivery_type': _deliveryType,
        'first_child': _firstChild,
        'feeding_type': _feedingType,
        'support_level': _supportLevel,
        'support_topics': _topics.toList(),
        'consent_version': consentVersion,
        'consent_at': DateTime.now().toUtc().toIso8601String(),
      });
      widget.onSaved();
      if (mounted && widget.initial != null) Navigator.of(context).maybePop();
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر الحفظ. تأكدي من الاتصال وحاولي مجددًا.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );

  /// One choice out of several (tap again to clear an optional choice).
  Widget _singleChoice(Map<String, String> options, String? value, void Function(String?) onChanged,
      {bool clearable = true}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: value == e.key,
            onSelected: (on) => onChanged(on ? e.key : (clearable ? null : value)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'تعديل الملف الشخصي' : 'الملف الشخصي')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text('أخبرينا قليلًا عنك لنقدّم لك اقتراحات أنسب. الحقول المعلّمة بـ * إلزامية.'),
              _section('تاريخ الولادة *'),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: _busy ? null : _pickDate,
                  child: Text(_deliveryDate == null ? 'اختاري التاريخ' : _dateText(_deliveryDate!)),
                ),
              ),
              _section('نوع الولادة'),
              _singleChoice(deliveryTypes, _deliveryType, (v) => setState(() => _deliveryType = v)),
              _section('هل هذا طفلك الأول؟'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('نعم'),
                    selected: _firstChild == true,
                    onSelected: (on) => setState(() => _firstChild = on ? true : null),
                  ),
                  ChoiceChip(
                    label: const Text('لا'),
                    selected: _firstChild == false,
                    onSelected: (on) => setState(() => _firstChild = on ? false : null),
                  ),
                ],
              ),
              _section('نوع التغذية'),
              _singleChoice(feedingTypes, _feedingType, (v) => setState(() => _feedingType = v)),
              _section('هل يوجد من يساعدك؟ *'),
              _singleChoice(supportLevels, _supportLevel, (v) => setState(() => _supportLevel = v),
                  clearable: false),
              _section('في أي المواضيع تحتاجين دعمًا؟ *'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in supportTopics.entries)
                    FilterChip(
                      label: Text(e.value),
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
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _consent,
                onChanged: _busy ? null : (v) => setState(() => _consent = v ?? false),
                title: const Text(consentText),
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
                child: Text(_busy ? 'جارٍ الحفظ...' : 'حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

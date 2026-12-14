import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import 'checkin_service.dart';

/// Daily check-in: mood, energy, stress, loneliness, sleep and pain.
class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  final _service = CheckinService();
  int? _mood;
  int? _energy;
  int? _stress;
  int? _loneliness;
  double _sleep = 6;
  double _pain = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  static const _faces = ['😞', '😕', '😐', '🙂', '😄'];

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  /// If she already answered today, show her answers so she can change them.
  Future<void> _prefill() async {
    try {
      final c = await _service.loadToday();
      if (c != null && mounted) {
        setState(() {
          _mood = (c['mood'] as num?)?.toInt();
          _energy = (c['energy'] as num?)?.toInt();
          _stress = (c['stress'] as num?)?.toInt();
          _loneliness = (c['loneliness'] as num?)?.toInt();
          _sleep = ((c['sleep_hours'] as num?)?.toDouble() ?? 6).clamp(0, 14).toDouble();
          _pain = ((c['pain'] as num?)?.toDouble() ?? 0).clamp(0, 10).toDouble();
        });
      }
    } catch (_) {
      // A new check-in can still be filled in if loading fails.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_mood == null || _energy == null || _stress == null || _loneliness == null) {
      setState(() => _error = S.t('errCheckin'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _service.saveToday({
        'mood': _mood,
        'energy': _energy,
        'stress': _stress,
        'loneliness': _loneliness,
        'sleep_hours': _sleep,
        'pain': _pain.round(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('checkinSaved'))));
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = '${S.t('saveFailed')}$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _scale(String icon, String title, String low, String high, int? value, void Function(int?) onChanged,
      {bool faces = false}) {
    return SectionCard(
      icon: icon,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 1; i <= 5; i++)
                ChoiceChip(
                  label: Text(faces ? _faces[i - 1] : '$i', style: TextStyle(fontSize: faces ? 22 : 16)),
                  showCheckmark: false,
                  selected: value == i,
                  onSelected: _busy ? null : (on) => onChanged(on ? i : null),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text('1 = $low   ·   5 = $high', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _slider(String icon, String title, String valueText, double value, double min, double max,
      int divisions, void Function(double) onChanged) {
    return SectionCard(
      icon: icon,
      title: '$title: $valueText',
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: valueText,
        onChanged: _busy ? null : onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(S.t('dailyCheckin'))),
      body: PageBackground(
        variant: 4,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      PageHeader(art: ArtKind.checkin, title: S.t('dailyCheckin'), subtitle: S.t('checkinIntro')),
                      _scale('💭', S.t('qMood'), S.t('mood1'), S.t('mood5'), _mood,
                          (v) => setState(() => _mood = v),
                          faces: true),
                      _scale('⚡', S.t('qEnergy'), S.t('energy1'), S.t('energy5'), _energy,
                          (v) => setState(() => _energy = v)),
                      _scale('🌿', S.t('qStress'), S.t('stress1'), S.t('stress5'), _stress,
                          (v) => setState(() => _stress = v)),
                      _scale('🤝', S.t('qLonely'), S.t('lonely1'), S.t('lonely5'), _loneliness,
                          (v) => setState(() => _loneliness = v)),
                      _slider('🌙', S.t('qSleep'), '${_sleep.toStringAsFixed(1)}${S.t('hoursUnit')}', _sleep, 0,
                          14, 28, (v) => setState(() => _sleep = v)),
                      _slider('🩹', S.t('qPain'), '${_pain.round()}', _pain, 0, 10, 10,
                          (v) => setState(() => _pain = v)),
                      Text(S.t('checkinDisclaimer'), style: Theme.of(context).textTheme.bodySmall),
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

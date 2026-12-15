import 'package:flutter/material.dart';

import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import '../checkin/checkin_screen.dart';
import '../checkin/checkin_service.dart';

/// Simple bar charts of the last 7 recorded check-ins.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _service = CheckinService();
  late Future<List<Map<String, dynamic>>> _future = _service.loadRecent(limit: 7);

  void _reload() {
    setState(() {
      _future = _service.loadRecent(limit: 7);
    });
  }

  double? _num(Map<String, dynamic> row, String key) => (row[key] as num?)?.toDouble();

  /// "2026-12-14" -> "14/12"
  String _dayLabel(dynamic date) {
    final d = DateTime.tryParse('$date');
    return d == null ? '' : '${d.day}/${d.month}';
  }

  String _fmt(double v) => v == v.roundToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);

  double? _average(List<double?> values) {
    final real = values.whereType<double>().toList();
    if (real.isEmpty) return null;
    return real.reduce((a, b) => a + b) / real.length;
  }

  Widget _chartCard(String icon, String title, List<Map<String, dynamic>> rows, String key, double max,
      Color color, {String unit = ''}) {
    final values = [for (final r in rows) _num(r, key)];
    final avg = _average(values);
    return SectionCard(
      icon: icon,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < rows.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(values[i] == null ? '-' : _fmt(values[i]!), style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Container(
                          width: 18,
                          height: values[i] == null ? 0.0 : ((values[i]! / max).clamp(0.0, 1.0) * 70).toDouble(),
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                        ),
                        const SizedBox(height: 4),
                        Text(_dayLabel(rows[i]['checkin_date']), style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (avg != null) ...[
            const SizedBox(height: 8),
            Text('${S.t('avgPrefix')}${_fmt(double.parse(avg.toStringAsFixed(1)))}$unit',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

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

  List<Widget> _body(AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const [Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))];
    }
    if (snapshot.hasError) {
      return [_message('${S.t('errProgress')}${snapshot.error}', buttonText: S.t('retry'), onPressed: _reload)];
    }
    // The database returns newest first; charts read oldest to newest.
    final rows = (snapshot.data ?? []).reversed.toList();
    if (rows.isEmpty) {
      return [
        _message(S.t('noProgress'),
            buttonText: S.t('dailyCheckin'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const CheckinScreen()))
                .then((_) => _reload())),
      ];
    }
    return [
      SectionCard(
        icon: '📅',
        title: S.t('daysRecorded'),
        child: Text('${rows.length}', style: Theme.of(context).textTheme.headlineSmall),
      ),
      _chartCard('💭', S.t('metricMood'), rows, 'mood', 5, const Color(0xFFF48FB1)),
      _chartCard('⚡', S.t('metricEnergy'), rows, 'energy', 5, const Color(0xFFFFB74D)),
      _chartCard('🌿', S.t('metricStress'), rows, 'stress', 5, const Color(0xFF81C784)),
      _chartCard('🤝', S.t('metricLonely'), rows, 'loneliness', 5, const Color(0xFF64B5F6)),
      _chartCard('🌙', S.t('metricSleep'), rows, 'sleep_hours', 12, const Color(0xFF9575CD)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(S.t('progress'))),
      body: PageBackground(
        variant: 6,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                PageHeader(art: ArtKind.chart, title: S.t('progress'), subtitle: S.t('progressSub')),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _future,
                  builder: (context, snapshot) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _body(snapshot),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

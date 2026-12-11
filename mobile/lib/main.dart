import 'package:flutter/material.dart';
import 'core/api_client.dart';

void main() => runApp(const RafiqaApp());

class RafiqaApp extends StatelessWidget {
  const RafiqaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rafiqa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B4EFF)), useMaterial3: true),
      home: const PreviewCheckinScreen(),
    );
  }
}

class PreviewCheckinScreen extends StatefulWidget {
  const PreviewCheckinScreen({super.key});
  @override
  State<PreviewCheckinScreen> createState() => _PreviewCheckinScreenState();
}

class _PreviewCheckinScreenState extends State<PreviewCheckinScreen> {
  final _api = ApiClient();
  double _mood = 3, _energy = 3, _sleep = 6.5, _stress = 3, _loneliness = 2;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.getRecommendationsPreview(
        mood: _mood.round(), energy: _energy.round(), sleepHours: _sleep,
        stress: _stress.round(), loneliness: _loneliness.round(),
      );
      setState(() => _result = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _slider(String label, double val, double min, double max, int div, ValueChanged<double> fn) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label: ${val % 1 == 0 ? val.toInt() : val.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
      Slider(value: val, min: min, max: max, divisions: div, onChanged: fn),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final recs = (_result?['recommendations'] as List<dynamic>?) ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Rafiqa - Daily Check-in Preview'), backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              _slider('Mood (1 - 5)', _mood, 1, 5, 4, (v) => setState(() => _mood = v)),
              _slider('Energy (1 - 5)', _energy, 1, 5, 4, (v) => setState(() => _energy = v)),
              _slider('Sleep Hours (0 - 24)', _sleep, 0, 24, 48, (v) => setState(() => _sleep = v)),
              _slider('Stress (1 - 5)', _stress, 1, 5, 4, (v) => setState(() => _stress = v)),
              _slider('Loneliness (1 - 5)', _loneliness, 1, 5, 4, (v) => setState(() => _loneliness = v)),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: _loading ? null : _submit, icon: const Icon(Icons.send), label: Text(_loading ? 'Analyzing...' : 'Get Recommendations')),
            ]))),
            const SizedBox(height: 16),
            if (_error != null) Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(_error ?? '', style: TextStyle(color: Colors.red.shade900)))),
            if (_result != null) ...[
              const Text('Recommendations:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...recs.map((r) {
                final m = r as Map<String, dynamic>;
                return Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.deepPurple),
                  title: Text(m['title']?.toString() ?? m['id']?.toString() ?? 'Recommendation'),
                  subtitle: Text(m['description']?.toString() ?? m.toString()),
                ));
              }),
            ],
          ],
        ),
      ),
    );
  }
}

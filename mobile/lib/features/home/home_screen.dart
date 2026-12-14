import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/profile_options.dart';
import '../onboarding/profile_screen.dart';

/// Placeholder home screen. The daily check-in and the recommendations will be added here.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.profile, required this.onProfileChanged});

  final Map<String, dynamic> profile;
  final VoidCallback onProfileChanged;

  int? _daysSinceBirth() {
    final d = profile['delivery_date'];
    if (d is! String) return null;
    final date = DateTime.tryParse(d);
    if (date == null) return null;
    return DateTime.now().difference(date).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final days = _daysSinceBirth();
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    final topics = (profile['support_topics'] as List? ?? [])
        .map((e) => supportTopics[e.toString()] ?? e.toString())
        .join('، ');
    return Scaffold(
      appBar: AppBar(
        title: const Text('MamaCare'),
        actions: [
          TextButton(
            onPressed: () => Supabase.instance.client.auth.signOut(),
            child: const Text('خروج'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('أهلًا بكِ', style: Theme.of(context).textTheme.headlineSmall),
              Text(email, textDirection: TextDirection.ltr),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ملفك الشخصي', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (days != null) Text('عمر الطفل: $days يومًا'),
                      Text('الدعم حولك: ${supportLevels[profile['support_level']] ?? '-'}'),
                      if (topics.isNotEmpty) Text('مواضيع تحتاجين دعمًا فيها: $topics'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(initial: profile, onSaved: onProfileChanged),
                  ),
                ),
                child: const Text('تعديل الملف الشخصي'),
              ),
              const SizedBox(height: 24),
              const Text('التقييم اليومي واقتراحات الدعم ستُضاف هنا قريبًا.'),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app.dart';
import '../../core/logo.dart';
import '../../core/page_background.dart';
import '../../core/profile_options.dart';
import '../../core/strings.dart';
import '../checkin/checkin_screen.dart';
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
        .map((e) {
      final pair = supportTopics[e.toString()];
      return pair == null ? e.toString() : S.pick(pair);
    }).join(S.isAr ? '، ' : ', ');
    final levelPair = supportLevels[profile['support_level']];
    return Scaffold(
      appBar: AppBar(
        title: const Text('MamaCare'),
        actions: [
          const LanguageToggle(),
          TextButton(
            onPressed: () => Supabase.instance.client.auth.signOut(),
            child: Text(S.t('signOut')),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: PageBackground(
        variant: 3,
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Center(child: MamaLogo(size: 90)),
              const SizedBox(height: 8),
              Text(S.t('welcome'), style: Theme.of(context).textTheme.headlineSmall),
              Text(email, textDirection: TextDirection.ltr),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.t('yourProfile'), style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (days != null) Text('${S.t('babyAge')}$days${S.t('days')}'),
                      Text('${S.t('support')}${levelPair == null ? '-' : S.pick(levelPair)}'),
                      if (topics.isNotEmpty) Text('${S.t('topicsNeeded')}$topics'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CheckinScreen()),
                ),
                child: Text(S.t('dailyCheckin')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(initial: profile, onSaved: onProfileChanged),
                  ),
                ),
                child: Text(S.t('editProfile')),
              ),
              const SizedBox(height: 24),
              Text(S.t('comingSoon')),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

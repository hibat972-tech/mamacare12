import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app.dart';
import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/profile_options.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import '../checkin/checkin_screen.dart';
import '../community/community_screen.dart';
import '../library/library_screen.dart';
import '../support/support_screen.dart';
import '../onboarding/profile_screen.dart';
import '../progress/progress_screen.dart';
import '../suggestions/suggestions_screen.dart';

/// Home page: a summary of the profile and the main actions.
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
    final topics = (profile['support_topics'] as List? ?? []).map((e) {
      final pair = supportTopics[e.toString()];
      return pair == null ? e.toString() : S.pick(pair);
    }).join(S.isAr ? '، ' : ', ');
    final levelPair = supportLevels[profile['support_level']];
    return Scaffold(
      extendBodyBehindAppBar: true,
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
      body: PageBackground(
        variant: 3,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: PageArt(ArtKind.home, size: 120)),
                const SizedBox(height: 8),
                Text(
                  S.t('welcome'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(email, textAlign: TextAlign.center, textDirection: TextDirection.ltr),
                const SizedBox(height: 18),
                SectionCard(
                  icon: '🌸',
                  title: S.t('yourProfile'),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (days != null)
                        InfoTile(
                          icon: '👶',
                          label: S.t('babyAgeLabel'),
                          value: '$days${S.t('days')}',
                          color: const Color(0xFFFFE9D6),
                        ),
                      InfoTile(
                        icon: '🤝',
                        label: S.t('supportLabel'),
                        value: levelPair == null ? '-' : S.pick(levelPair),
                        color: const Color(0xFFE6F2FF),
                      ),
                      if (topics.isNotEmpty)
                        InfoTile(
                          icon: '🌿',
                          label: S.t('topicsLabel'),
                          value: topics,
                          color: const Color(0xFFE4F5EA),
                        ),
                    ],
                  ),
                ),
                ActionCard(
                  icon: '🌙',
                  title: S.t('dailyCheckin'),
                  subtitle: S.t('checkinSub'),
                  color: const Color(0xFFE8EAF6),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const CheckinScreen()),
                  ),
                ),
                ActionCard(
                  icon: '💡',
                  title: S.t('todaySuggestions'),
                  subtitle: S.t('suggestionsCardSub'),
                  color: const Color(0xFFFFF3C4),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SuggestionsScreen()),
                  ),
                ),
                ActionCard(
                  icon: '📈',
                  title: S.t('progress'),
                  subtitle: S.t('progressCardSub'),
                  color: const Color(0xFFDDF3E4),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ProgressScreen()),
                  ),
                ),
                ActionCard(
                  icon: '📖', title: S.pick(['مكتبة المعرفة','Knowledge library']),
                  subtitle: S.pick(['معلومات منظمة حسب احتياجك','Browse useful information']),
                  color: const Color(0xFFE4F0FF),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LibraryScreen())),
                ),
                ActionCard(
                  icon: '🤝', title: S.pick(['مجتمع الأمهات','Mothers community']),
                  subtitle: S.pick(['مساحة عامة مشتركة للتشجيع','One shared space for encouragement']),
                  color: const Color(0xFFF1E5F6),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CommunityScreen())),
                ),
                ActionCard(
                  icon: '💜', title: S.pick(['الدعم والمساعدة','Support and help']),
                  color: const Color(0xFFFCE4EC),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SupportScreen())),
                ),
                ActionCard(
                  icon: '✏️',
                  title: S.t('editProfile'),
                  color: const Color(0xFFFCE4EC),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfileScreen(initial: profile, onSaved: onProfileChanged),
                    ),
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

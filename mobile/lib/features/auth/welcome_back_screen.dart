import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app.dart';
import '../../core/page_art.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';

/// Shown when the app opens and a saved session exists:
/// continue with it, sign in with another account, or create a new account.
class WelcomeBackScreen extends StatelessWidget {
  const WelcomeBackScreen({
    super.key,
    required this.onContinue,
    required this.onOtherAccount,
    required this.onCreateAccount,
  });

  final VoidCallback onContinue;
  final VoidCallback onOtherAccount;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(actions: const [LanguageToggle()]),
      body: PageBackground(
        variant: 0,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: PageArt(ArtKind.baby, size: 120)),
                const SizedBox(height: 12),
                Text(S.t('welcomeBack'),
                    style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onContinue,
                  child: Text('${S.t('continueAs')}$email'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: onOtherAccount, child: Text(S.t('useAnother'))),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: onCreateAccount, child: Text(S.t('createNew'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

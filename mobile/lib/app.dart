import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/strings.dart';
import 'features/auth/auth_screen.dart';
import 'features/onboarding/profile_gate.dart';

class MamaCareApp extends StatelessWidget {
  const MamaCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app when the language changes (text and direction).
    return ValueListenableBuilder<String?>(
      valueListenable: S.lang,
      builder: (context, lang, _) {
        return MaterialApp(
          title: 'MamaCare',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8E6C9E)),
          ),
          builder: (context, child) => Directionality(
            textDirection: S.isAr ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          home: !AppConfig.isConfigured
              ? const ConfigMissingScreen()
              : (lang == null ? const LanguageScreen() : const AuthGate()),
        );
      },
    );
  }
}

/// First screen: the user chooses Arabic or English.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('MamaCare', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              const Text('اختاري اللغة / Choose your language', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => S.lang.value = 'ar', child: const Text('العربية')),
              const SizedBox(height: 8),
              FilledButton(onPressed: () => S.lang.value = 'en', child: const Text('English')),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small button that switches between Arabic and English.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => S.lang.value = S.isAr ? 'en' : 'ar',
      child: Text(S.t('langSwitch')),
    );
  }
}

/// Shows the sign-in screen, or the profile flow when a session exists.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = auth.currentSession;
        if (session == null) return const AuthScreen();
        return ProfileGate(key: ValueKey(session.user.id));
      },
    );
  }
}

class ConfigMissingScreen extends StatelessWidget {
  const ConfigMissingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(S.t('configMissing'), textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

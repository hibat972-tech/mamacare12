import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/logo.dart';
import 'core/page_background.dart';
import 'core/strings.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/welcome_back_screen.dart';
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
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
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
      body: PageBackground(
        variant: 0,
        hasAppBar: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: MamaLogo(size: 130)),
                const SizedBox(height: 12),
                Text('MamaCare',
                    style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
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

/// Decides what to show: a welcome-back choice (when a saved session exists at start-up),
/// the sign-in / register screen, or the profile flow.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = Supabase.instance.client.auth;
  // With a saved session the user first chooses what to do; otherwise go straight on.
  late bool _decided = _auth.currentSession == null;
  bool _startRegister = false;

  Future<void> _switchAccount({required bool register}) async {
    await _auth.signOut();
    if (!mounted) return;
    setState(() {
      _decided = true;
      _startRegister = register;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = _auth.currentSession;
        if (session == null) {
          return AuthScreen(key: ValueKey(_startRegister), initialRegister: _startRegister);
        }
        if (!_decided) {
          return WelcomeBackScreen(
            onContinue: () => setState(() => _decided = true),
            onOtherAccount: () => _switchAccount(register: false),
            onCreateAccount: () => _switchAccount(register: true),
          );
        }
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

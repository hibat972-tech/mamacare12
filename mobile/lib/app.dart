import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'features/auth/auth_screen.dart';
import 'features/onboarding/profile_gate.dart';

class MamaCareApp extends StatelessWidget {
  const MamaCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MamaCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8E6C9E)),
      ),
      // The app is Arabic, so the whole interface is right-to-left.
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: AppConfig.isConfigured ? const AuthGate() : const ConfigMissingScreen(),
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
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'الإعدادات ناقصة: شغّلي التطبيق مع SUPABASE_URL و SUPABASE_KEY (انظري docs/Run_on_Chrome_Guide.pdf).',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

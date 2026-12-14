import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../home/home_screen.dart';
import 'profile_screen.dart';
import 'profile_service.dart';

/// Loads the profile: no profile yet -> onboarding form, otherwise the home screen.
class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key});

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  final _service = ProfileService();
  late Future<Map<String, dynamic>?> _future = _service.load();

  void _reload() {
    setState(() {
      _future = _service.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('${S.t('loadFailed')}${snapshot.error}', textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _reload, child: Text(S.t('retry'))),
                ],
              ),
            ),
          );
        }
        final profile = snapshot.data;
        if (profile == null) {
          return ProfileScreen(onSaved: _reload);
        }
        return HomeScreen(profile: profile, onProfileChanged: _reload);
      },
    );
  }
}

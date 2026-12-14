import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: const String.fromEnvironment('SUPABASE_URL'), publishableKey: const String.fromEnvironment('SUPABASE_KEY'));
  runApp(const MaterialApp(home: Demo()));
}
class Demo extends StatefulWidget {
  const Demo({super.key});
  @override State<Demo> createState() => _DemoState();
}
class _DemoState extends State<Demo> {
  final db = Supabase.instance.client;
  final email = TextEditingController(), password = TextEditingController();
  String message = 'Synthetic test data only';
  bool busy = false;
  Future<void> run(Future<String> Function() action) async {
    setState(() => busy = true);
    try { final result = await action(); if (mounted) setState(() => message = result); }
    catch (_) { if (mounted) setState(() => message = 'Request failed. Check configuration and session.'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rafiqa • integration demo')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Development only — no real health information'),
      TextField(controller: email, decoration: const InputDecoration(labelText: 'Test email')),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
      ElevatedButton(onPressed: busy ? null : () => run(() async {await db.auth.signUp(email: email.text.trim(), password: password.text); return 'Check email confirmation, then sign in.';}), child: const Text('Create test account')),
      ElevatedButton(onPressed: busy ? null : () => run(() async {await db.auth.signInWithPassword(email: email.text.trim(), password: password.text); return 'Signed in';}), child: const Text('Sign in')),
      ElevatedButton(onPressed: busy ? null : () => run(() async {
        final uid = db.auth.currentUser!.id;
        await db.from('mother_profiles').upsert({'mother_id':uid,'delivery_date':'2026-01-01','support_level':'sometimes'});
        await db.from('daily_checkins').upsert({'mother_id':uid,'checkin_date':'2026-01-20','mood':3,'energy':2,'sleep_hours':5});
        return 'Synthetic check-in saved';
      }), child: const Text('Save fictional check-in')),
      ElevatedButton(onPressed: busy ? null : () => run(() async {
        const base = String.fromEnvironment('API_URL');
        final token = db.auth.currentSession!.accessToken;
        final result = await http.get(Uri.parse('$base/demo/summary'), headers: {'Authorization':'Bearer $token'}).timeout(const Duration(seconds: 15));
        if (result.statusCode != 200) return 'API error ${result.statusCode}';
        return result.body;
      }), child: const Text('Read summary from FastAPI')),
      ElevatedButton(onPressed: busy ? null : () => run(() async {await db.auth.signOut(); return 'Signed out';}), child: const Text('Sign out')),
      SelectableText(message),
    ]),
  );
}

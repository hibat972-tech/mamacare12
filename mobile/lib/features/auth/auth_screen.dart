import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app.dart';
import '../../core/logo.dart';
import '../../core/page_background.dart';
import '../../core/strings.dart';

/// Registration and login in one screen (Supabase Auth).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialRegister = false});

  final bool initialRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _registerMode = widget.initialRegister;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final auth = Supabase.instance.client.auth;
    try {
      if (_registerMode) {
        final res = await auth.signUp(email: _email.text.trim(), password: _password.text);
        if (res.session == null && mounted) {
          setState(() => _message = S.t('accountCreated'));
        }
      } else {
        await auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
      }
      // Lets the browser offer to save the credentials for next time.
      TextInput.finishAutofillContext();
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = '${S.t('failed')}${e.message}');
    } catch (_) {
      if (mounted) setState(() => _message = S.t('genericError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('MamaCare'), actions: const [LanguageToggle()]),
      body: PageBackground(
        variant: 1,
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Center(child: MamaLogo(size: 100)),
              const SizedBox(height: 8),
              Text(
                _registerMode ? S.t('register') : S.t('login'),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                S.t('demoNote'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AutofillGroup(
                child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: S.t('email')),
                      validator: (v) =>
                          (v == null || !v.contains('@')) ? S.t('emailInvalid') : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: [_registerMode ? AutofillHints.newPassword : AutofillHints.password],
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: S.t('password')),
                      validator: (v) =>
                          (v == null || v.length < 6) ? S.t('passwordShort') : null,
                    ),
                  ],
                ),
              ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_registerMode ? S.t('createBtn') : S.t('enter')),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _registerMode = !_registerMode;
                          _message = null;
                        }),
                child: Text(_registerMode ? S.t('haveAccount') : S.t('noAccount')),
              ),
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(_message!, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

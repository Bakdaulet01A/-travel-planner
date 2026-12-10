import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/env.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_view.dart';
import 'auth_model.dart';
import 'fake_auth_repository.dart';
import 'widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthModel>().signIn(
      _username.text.trim(),
      _password.text,
    );
    if (!ok || !mounted) return;
    await Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final error = auth.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LoginHeader(),
                    const SizedBox(height: 32),
                    _usernameField(),
                    const SizedBox(height: 12),
                    _passwordField(),
                    if (error != null) _errorText(ErrorView.messageFor(error)),
                    const SizedBox(height: 24),
                    BusyButton(
                      label: 'Sign in',
                      busy: auth.busy,
                      onPressed: _submit,
                    ),
                    if (Env.useFakes) _fakeHint(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _usernameField() => TextFormField(
    controller: _username,
    decoration: const InputDecoration(
      labelText: 'Username',
      prefixIcon: Icon(Icons.person_outline_rounded),
    ),
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.username],
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (value) => (value == null || value.trim().length < 3)
        ? 'Enter at least 3 characters'
        : null,
  );

  Widget _passwordField() => TextFormField(
    controller: _password,
    obscureText: _hidden,
    decoration: InputDecoration(
      labelText: 'Password',
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(
          _hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.password],
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    onFieldSubmitted: (_) => _submit(),
    validator: (value) =>
        (value == null || value.length < 6) ? 'At least 6 characters' : null,
  );

  Widget _errorText(String message) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  Widget _fakeHint() => const Padding(
    padding: EdgeInsets.only(top: 16),
    child: Text(
      'Offline demo: any username, password ${FakeAuthRepository.demoPassword}',
      textAlign: TextAlign.center,
    ),
  );
}

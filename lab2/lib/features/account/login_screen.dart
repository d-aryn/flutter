import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_view.dart';
import 'auth_model.dart';
import 'fake_auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    // read, not watch: this is a callback. AuthModel flips signedIn and
    // the App swaps LoginScreen for the shell — no Navigator call here.
    await context.read<AuthModel>().signIn(
      _username.text.trim(),
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final error = auth.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.auto_stories, size: 64),
            const SizedBox(height: 24),
            _UsernameField(controller: _username),
            const SizedBox(height: 12),
            _PasswordField(controller: _password, onDone: _submit),
            const SizedBox(height: 8),
            const Text(
              'Demo account: ${FakeAuthRepository.username} / '
              '${FakeAuthRepository.password}',
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                ErrorView.describe(error).text,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            BusyButton(busy: auth.busy, onPressed: _submit, label: 'Sign in'),
          ],
        ),
      ),
    );
  }
}

class _UsernameField extends StatelessWidget {
  const _UsernameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: const InputDecoration(
      labelText: 'Username',
      border: OutlineInputBorder(),
    ),
    autocorrect: false,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.username],
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (v) =>
        (v == null || v.trim().length < 3) ? 'At least 3 characters' : null,
  );
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({required this.controller, required this.onDone});

  final TextEditingController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: const InputDecoration(
      labelText: 'Password',
      border: OutlineInputBorder(),
    ),
    obscureText: true,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.password],
    onFieldSubmitted: (_) => onDone(),
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (v) =>
        (v == null || v.length < 6) ? 'At least 6 characters' : null,
  );
}

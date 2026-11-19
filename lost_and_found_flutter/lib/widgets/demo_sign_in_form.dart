import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_client/serverpod_client.dart';

import '../config/theme.dart';

/// Sign-in for a hosted demo, where accounts are made ahead of time: email
/// and password only, with no sign-up or password reset (both email a code,
/// and the demo sends no email; the server refuses them too).
class DemoSignInForm extends StatefulWidget {
  const DemoSignInForm({
    super.key,
    required this.client,
    this.onAuthenticated,
    this.onError,
  });

  final ServerpodClientShared client;
  final VoidCallback? onAuthenticated;
  final void Function(Object error)? onError;

  @override
  State<DemoSignInForm> createState() => _DemoSignInFormState();
}

class _DemoSignInFormState extends State<DemoSignInForm> {
  late final _auth = EmailAuthController(
    client: widget.client,
    onAuthenticated: widget.onAuthenticated,
    onError: widget.onError,
  );
  bool _hidden = true;

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: _auth,
      builder: (context, _) => AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sign in', style: text.titleLarge),
            const SizedBox(height: AppTheme.spaceMD),
            TextField(
              controller: _auth.emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            TextField(
              controller: _auth.passwordController,
              obscureText: _hidden,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _auth.login(),
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  tooltip: _hidden ? 'Show password' : 'Hide password',
                  icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
            ),
            if (_auth.errorMessage case final error?) ...[
              const SizedBox(height: AppTheme.spaceSM),
              Text(error, style: TextStyle(color: AppTheme.errorColor)),
            ],
            const SizedBox(height: AppTheme.spaceLG),
            FilledButton(
              onPressed: _auth.isLoading ? null : _auth.login,
              child: Text(_auth.isLoading ? 'Signing in…' : 'Sign in'),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              'Accounts for this demo are set up by the desk. Ask staff if '
              'you need one.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

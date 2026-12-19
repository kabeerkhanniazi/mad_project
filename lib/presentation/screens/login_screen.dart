/// S01 Account access (template: FORM). Sign in or create an account.
/// Firebase Authentication plugs in here next week; today the button just
/// opens Home.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../providers/settings_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/disclaimer_text.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').isEmpty) return 'Enter your password';
  if (value!.length < 6) return 'Use at least 6 characters';
  return null;
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.createAccount = false});

  /// Opens on the "Create account" tab instead of "Sign in".
  final bool createAccount;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _name = TextEditingController();
  late var _creating = widget.createAccount;

  @override
  void dispose() {
    _password.dispose();
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    // Still a demo login: only the name and email are kept (on the device).
    // The password is checked and then thrown away, never stored.
    try {
      await ref
          .read(settingsRepositoryProvider)
          .update(
            email: _email.text.trim(),
            name: _creating ? _name.text.trim() : null,
          );
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e');
      return;
    }
    if (mounted) context.go('/home');
  }

  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (context) => const _ResetPasswordDialog(),
    );
    if (email != null && mounted) {
      showSnack(context, 'Reset request validated for $email (demo).');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: const Text('Welcome')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gap.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Fitness and Habit Tracker',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: Gap.s),
              const SizedBox(height: Gap.m),
              Text(
                'Lab build: any email and a 6-character password open the '
                'app. Nothing is sent anywhere.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: Gap.l),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Sign in')),
                  ButtonSegment(value: true, label: Text('Create account')),
                ],
                selected: {_creating},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _creating = s.first),
              ),
              const SizedBox(height: Gap.l),
              if (_creating) ...[
                TextFormField(
                  key: const Key('login-name'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Display name'),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Enter a name to show in the app'
                      : null,
                ),
                const SizedBox(height: Gap.m),
              ],
              TextFormField(
                key: const Key('login-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                ),
                validator: validateEmail,
              ),
              const SizedBox(height: Gap.m),
              TextFormField(
                key: const Key('login-password'),
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: validatePassword,
              ),
              if (_creating) ...[
                const SizedBox(height: Gap.m),
                TextFormField(
                  key: const Key('login-confirm'),
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                  ),
                  validator: (v) =>
                      v != _password.text ? 'Passwords do not match' : null,
                ),
              ] else
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
              const SizedBox(height: Gap.m),
              PrimaryButton(
                key: const Key('login-submit'),
                label: _creating ? 'Create account' : 'Sign in',
                onPressed: _submit,
              ),
              const SizedBox(height: Gap.l),
              const DisclaimerText(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog();

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Reset password'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
        validator: validateEmail,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.pop(context, _email.text.trim());
          }
        },
        child: const Text('Check reset request'),
      ),
    ],
  );
}

/// S01 Account access (template: FORM). Sign in or create an account with
/// Firebase Authentication, or ask for a password reset email.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';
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
  const LoginScreen({super.key, this.createAccount = false, this.from});

  /// Opens on the "Create account" tab instead of "Sign in".
  final bool createAccount;

  /// The screen the login guard stopped, opened again after signing in.
  final String? from;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _name = TextEditingController();
  late var _creating = widget.createAccount;
  var _busy = false;

  /// Firebase's answer, such as "Email or password is incorrect".
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final email = _email.text.trim();
    try {
      // Firebase checks the password; the app never stores it.
      final user = _creating
          ? await auth.createAccount(
              name: _name.text.trim(),
              email: email,
              password: _password.text,
            )
          : await auth.signIn(email: email, password: _password.text);
      // The phone keeps the name and email for the screens that show them.
      await settings.update(
        email: user.email,
        name: user.displayName.isEmpty ? null : user.displayName,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
      return;
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e');
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    // Back to the screen the guard stopped; only paths inside the app.
    final from = widget.from;
    if (!mounted) return;
    context.go(from != null && from.startsWith('/') ? from : '/home');
  }

  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (context) => const _ResetPasswordDialog(),
    );
    if (email == null || !mounted) return;
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        showSnack(
          context,
          'If an account exists for $email, a reset link is on its way.',
        );
      }
    } on AuthException catch (e) {
      if (mounted) showSnack(context, e.message);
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
                'Your account is kept by Firebase. Workouts and habits stay '
                'on this phone.',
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
              if (_error != null) ...[
                const SizedBox(height: Gap.m),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    key: const Key('login-error'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: Gap.m),
              PrimaryButton(
                key: const Key('login-submit'),
                label: _busy
                    ? 'Please wait'
                    : (_creating ? 'Create account' : 'Sign in'),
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
        child: const Text('Send reset link'),
      ),
    ],
  );
}

import 'package:material_ui/material_ui.dart';

import '../../data/local_word_store.dart';
import '../../models/user_profile.dart';
import '../../widgets/wordiva_brand.dart';

enum AuthMode { login, signup }

String? _validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.length < 2) return 'Please enter your full name.';
  return null;
}

String? _validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
    return 'Please enter a valid email address.';
  }
  return null;
}

String? _validatePassword(String? value) {
  if ((value?.length ?? 0) < 6) {
    return 'Password must be at least 6 characters long.';
  }
  return null;
}

String? _validateConfirmPassword(String password, String? confirm) {
  if (confirm != password) return 'Passwords do not match.';
  return null;
}

int _passwordStrength(String value) {
  if (value.isEmpty) return 0;
  var score = 1;
  if (value.length >= 8) score++;
  if (value.contains(RegExp(r'[A-Z]')) && value.contains(RegExp(r'[a-z]'))) {
    score++;
  }
  if (value.contains(RegExp(r'[0-9\W]'))) score++;
  return score;
}

class AuthPanel extends StatefulWidget {
  const AuthPanel({
    required this.store,
    required this.onAuthenticated,
    this.initialMode = AuthMode.login,
    this.onModeChanged,
    super.key,
  });

  final LocalWordStore store;
  final AuthMode initialMode;
  final ValueChanged<UserProfile> onAuthenticated;
  final ValueChanged<AuthMode>? onModeChanged;

  @override
  State<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<AuthPanel> {
  late AuthMode _mode = widget.initialMode;
  String? _error;
  bool _busy = false;

  void _setMode(AuthMode mode) {
    setState(() {
      _mode = mode;
      _error = null;
    });
    widget.onModeChanged?.call(mode);
  }

  Future<void> _submit({
    required String name,
    required String email,
    required String password,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = _mode == AuthMode.signup
          ? await widget.store.signUp(
              name: name,
              email: email,
              password: password,
            )
          : await widget.store.signIn(email: email, password: password);
      if (!mounted) return;
      widget.onAuthenticated(profile);
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _guest() async {
    final profile = await widget.store.continueAsGuest();
    if (!mounted) return;
    widget.onAuthenticated(profile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.08),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WordivaBrandMark(logoSize: 30, gap: 8),
          const SizedBox(height: 20),
          Text(
            _mode == AuthMode.login ? 'Welcome back' : 'Create your account',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _mode == AuthMode.login
                ? 'Sign in to keep building your vocabulary.'
                : 'Start learning words that make you sound confident.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SegmentedButton<AuthMode>(
            key: const ValueKey('auth-mode-toggle'),
            segments: const [
              ButtonSegment(
                value: AuthMode.login,
                label: Text('Sign in'),
                icon: Icon(Icons.login_outlined, size: 17),
              ),
              ButtonSegment(
                value: AuthMode.signup,
                label: Text('Sign up'),
                icon: Icon(Icons.person_add_outlined, size: 17),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) => _setMode(selection.first),
          ),
          const SizedBox(height: 18),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      size: 18, color: scheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            child: _mode == AuthMode.login
                ? _LoginForm(
                    key: const ValueKey('login-form'),
                    busy: _busy,
                    onSubmit: _submit,
                    onForgotPassword: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Reset password'),
                        content: const Text(
                          'Wordiva stores your account locally on this device. '
                          'If you forgot your password, create a new account or '
                          'continue as a guest.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _SignupForm(
                    key: const ValueKey('signup-form'),
                    busy: _busy,
                    onSubmit: _submit,
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Divider(color: scheme.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: theme.textTheme.labelMedium),
              ),
              Expanded(child: Divider(color: scheme.outlineVariant)),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const ValueKey('auth-guest-button'),
            onPressed: _busy ? null : _guest,
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Continue as guest'),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () =>
                  _setMode(_mode == AuthMode.login ? AuthMode.signup : AuthMode.login),
              child: Text(
                _mode == AuthMode.login
                    ? 'New to Wordiva? Create an account'
                    : 'Already have an account? Sign in',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({
    required this.busy,
    required this.onSubmit,
    required this.onForgotPassword,
    super.key,
  });

  final bool busy;
  final Future<void> Function({
    required String name,
    required String email,
    required String password,
  }) onSubmit;
  final VoidCallback onForgotPassword;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      name: '',
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            key: const ValueKey('auth-email-field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email address',
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.mail_outline),
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('auth-password-field'),
            controller: _passwordController,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'At least 6 characters',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
            validator: _validatePassword,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: widget.onForgotPassword,
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('auth-submit-button'),
              onPressed: widget.busy ? null : _submit,
              icon: widget.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(widget.busy ? 'Signing in…' : 'Sign in'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignupForm extends StatefulWidget {
  const _SignupForm({
    required this.busy,
    required this.onSubmit,
    super.key,
  });

  final bool busy;
  final Future<void> Function({
    required String name,
    required String email,
    required String password,
  }) onSubmit;

  @override
  State<_SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<_SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateTerms(bool? _) =>
      _acceptedTerms ? null : 'Please accept the terms to continue.';

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strength = _passwordStrength(_passwordController.text);
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            key: const ValueKey('auth-name-field'),
            controller: _nameController,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            decoration: const InputDecoration(
              labelText: 'Full name',
              hintText: 'Alex Morgan',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: _validateName,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('auth-email-field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email address',
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.mail_outline),
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('auth-password-field'),
            controller: _passwordController,
            obscureText: _obscure,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Create a strong password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
            validator: _validatePassword,
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: i == 3 ? 8 : 5),
                  decoration: BoxDecoration(
                    color: i < strength
                        ? (strength <= 1
                            ? theme.colorScheme.error
                            : strength == 2
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.primary)
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            Text(
              strength <= 1
                  ? 'Weak'
                  : strength == 2
                  ? 'Fair'
                  : strength == 3
                  ? 'Good'
                  : 'Strong',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: strength <= 1
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
            ),
          ],
        ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('auth-confirm-password-field'),
            controller: _confirmController,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Confirm password',
              hintText: 'Repeat your password',
              prefixIcon: Icon(Icons.lock_reset_outlined),
            ),
            validator: (value) => _validateConfirmPassword(
              _passwordController.text,
              value,
            ),
          ),
          const SizedBox(height: 8),
          FormField<bool>(
            validator: _validateTerms,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      onChanged: (value) {
                        setState(() => _acceptedTerms = value ?? false);
                        field.didChange(_acceptedTerms);
                      },
                    ),
                    Expanded(
                      child: Text(
                        'I agree to the Terms of Use and Privacy Policy',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                if (field.errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      field.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('auth-submit-button'),
              onPressed: widget.busy ? null : _submit,
              icon: widget.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_add_alt),
              label: Text(widget.busy ? 'Creating account…' : 'Create account'),
            ),
          ),
        ],
      ),
    );
  }
}

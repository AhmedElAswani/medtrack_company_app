import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../widgets/medtrack_brand.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onSignIn,
    this.onLogin,
    this.initialError,
    this.initialEmail,
    this.requiresTwoFactor = false,
  });

  final VoidCallback? onSignIn;
  final Future<bool> Function({
    required String email,
    required String password,
    required bool rememberMe,
    String? twoFactorCode,
    String? recoveryCode,
  })?
  onLogin;
  final String? initialError;
  final Future<String?>? initialEmail;
  final bool requiresTwoFactor;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _twoFactorController = TextEditingController();
  bool _rememberMe = true;
  bool _hidePassword = true;
  bool _useRecoveryCode = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = widget.initialError;
    final initialEmail = widget.initialEmail;
    if (initialEmail != null) {
      initialEmail.then((email) {
        if (email != null && email.isNotEmpty && mounted) {
          setState(() => _emailController.text = email);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialError != widget.initialError) {
      _error = widget.initialError;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _twoFactorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  const MedTrackBrand(),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Company Login',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Access your company dashboard',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.secondaryText),
                            ),
                            const SizedBox(height: 22),
                            TextFormField(
                              key: const ValueKey('login-email'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: _validateEmail,
                            ),
                            const SizedBox(height: 13),
                            TextFormField(
                              key: const ValueKey('login-password'),
                              controller: _passwordController,
                              obscureText: _hidePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _hidePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: _validatePassword,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            if (widget.requiresTwoFactor) ...[
                              const SizedBox(height: 13),
                              TextFormField(
                                key: const ValueKey('login-two-factor-code'),
                                controller: _twoFactorController,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  labelText: _useRecoveryCode
                                      ? 'Recovery Code'
                                      : 'Authenticator Code',
                                  prefixIcon: const Icon(
                                    Icons.verified_user_outlined,
                                  ),
                                ),
                                validator: (value) =>
                                    (value ?? '').trim().isEmpty
                                    ? 'Enter your verification code'
                                    : null,
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => setState(() {
                                    _useRecoveryCode = !_useRecoveryCode;
                                    _twoFactorController.clear();
                                  }),
                                  child: Text(
                                    _useRecoveryCode
                                        ? 'Use authenticator code'
                                        : 'Use a recovery code',
                                  ),
                                ),
                              ),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  height: 40,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        key: const ValueKey('remember-me'),
                                        value: _rememberMe,
                                        onChanged: (value) => setState(
                                          () => _rememberMe = value ?? false,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const Text(
                                        'Remember me',
                                        style: TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  key: const ValueKey('forgot-password'),
                                  onPressed: _showForgotPassword,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                  ),
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                key: const ValueKey('sign-in'),
                                onPressed: _submitting ? null : _submit,
                                child: _submitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Text('Login'),
                              ),
                            ),
                            const SizedBox(height: 13),
                            SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                key: const ValueKey('microsoft-sign-in'),
                                onPressed: _showMicrosoftNotice,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _MicrosoftMark(),
                                    SizedBox(width: 9),
                                    Flexible(
                                      child: Text(
                                        'Continue with Microsoft',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Use your registered CompanyAdmin credentials.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.secondaryText),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    key: const ValueKey('contact-support'),
                    onPressed: _showSupport,
                    child: const Text('Need help? Contact Support'),
                  ),
                  const SizedBox(height: 20),
                  const _LoginIllustration(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Enter your company email';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    if (widget.onLogin != null) {
      final success = await widget.onLogin!(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
        twoFactorCode: widget.requiresTwoFactor && !_useRecoveryCode
            ? _twoFactorController.text.trim()
            : null,
        recoveryCode: widget.requiresTwoFactor && _useRecoveryCode
            ? _twoFactorController.text.trim()
            : null,
      );
      if (!mounted) {
        return;
      }
      if (!success) {
        setState(() => _submitting = false);
      }
      return;
    }
    widget.onSignIn?.call();
    if (mounted) {
      setState(() => _submitting = false);
    }
  }

  Future<void> _showForgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => _PasswordResetDialog(
        initialEmail: _emailController.text.trim(),
        validateEmail: _validateEmail,
      ),
    );
    if (email != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset is not available in the backend API.'),
        ),
      );
    }
  }

  void _showMicrosoftNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Microsoft sign-in is a visual prototype. Use company credentials.',
        ),
      ),
    );
  }

  Future<void> _showSupport() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Our support team can help with company account access.'),
            SizedBox(height: 12),
            SelectableText('support@medtrack.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _PasswordResetDialog extends StatefulWidget {
  const _PasswordResetDialog({
    required this.initialEmail,
    required this.validateEmail,
  });

  final String initialEmail;
  final String? Function(String?) validateEmail;

  @override
  State<_PasswordResetDialog> createState() => _PasswordResetDialogState();
}

class _PasswordResetDialogState extends State<_PasswordResetDialog> {
  late final TextEditingController _emailController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset your password'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('reset-email'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Company email'),
          validator: widget.validateEmail,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, _emailController.text.trim());
            }
          },
          child: const Text('Send Reset Link'),
        ),
      ],
    );
  }
}

class _MicrosoftMark extends StatelessWidget {
  const _MicrosoftMark();

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFF25022),
      Color(0xFF7FBA00),
      Color(0xFF00A4EF),
      Color(0xFFFFB900),
    ];
    return SizedBox(
      width: 18,
      height: 18,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final color in colors)
            Container(width: 8, height: 8, color: color),
        ],
      ),
    );
  }
}

class _LoginIllustration extends StatelessWidget {
  const _LoginIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 82,
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 17),
            child: Icon(
              Icons.medication_liquid_rounded,
              size: 38,
              color: AppColors.teal,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Icon(
              Icons.medication_rounded,
              size: 64,
              color: AppColors.deepGreen,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 17),
            child: Icon(
              Icons.medication_liquid_rounded,
              size: 38,
              color: AppColors.teal,
            ),
          ),
        ],
      ),
    );
  }
}

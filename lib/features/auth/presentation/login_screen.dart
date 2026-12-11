import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';

/// Sign-in form. Try: wrong@example.com → error snackbar,
/// any other valid email + 6-char password → success.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    await Future<void>.delayed(
      const Duration(milliseconds: 900),
    ); // fake API call
    if (!mounted) return;
    setState(() => _submitting = false);

    if (_email.text.trim() == 'wrong@example.com') {
      setState(() => _error = 'Incorrect email or password.');
      showAppSnackBar(context, 'Sign in failed', intent: AppIntent.error);
      return;
    }
    AppToast.show(context, 'Welcome back!', intent: AppIntent.success);
    context.go(DemoRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'Sign in',
        variant: AppHeaderVariant.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppLogo(height: 72),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Welcome back',
                      textAlign: TextAlign.center,
                      style: context.textStyles.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (_error != null) ...[
                      AppAlert(
                        intent: AppIntent.error,
                        message: _error!,
                        onDismiss: () => setState(() => _error = null),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    AppTextField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: _email,
                      isRequired: true,
                      validator: AppValidators.email(),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPasswordField(
                      controller: _password,
                      isRequired: true,
                      validator: AppValidators.minLength(6),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: AppCheckbox(
                            label: 'Remember me',
                            value: _remember,
                            onChanged: (v) =>
                                setState(() => _remember = v ?? false),
                          ),
                        ),
                        AppButton(
                          label: 'Forgot?',
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.small,
                          onPressed: () => showAppAlertDialog(
                            context,
                            title: 'Reset password',
                            message: 'We sent a reset link to your email.',
                            intent: AppIntent.info,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Sign in',
                      size: AppButtonSize.large,
                      expand: true,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const AppDivider(label: 'OR', spacing: AppSpacing.xl),
                    AppButton(
                      label: 'Continue with Google',
                      leadingIcon: Icons.g_mobiledata,
                      variant: AppButtonVariant.outlined,
                      expand: true,
                      onPressed: () => AppToast.show(
                        context,
                        'Social login is not wired up in this demo',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Create an account',
                      variant: AppButtonVariant.text,
                      onPressed: () => context.push(DemoRoutes.register),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';

/// Three-step sign-up wizard using every form widget.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // One form key per step so we only validate the visible step.
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  final _password = TextEditingController();
  int _step = 0;

  // Step 1
  String _name = '';
  String _email = '';
  String _bio = '';
  // Step 2
  String? _country;
  String _plan = 'free';
  String? _planError;
  DateTime? _birthday;
  TimeOfDay? _contactTime;
  double _experience = 2;
  RangeValues _budget = const RangeValues(100, 500);
  // Step 3
  bool _acceptTerms = false;
  bool _newsletter = true;

  static const _steps = [
    AppStep(title: 'Account'),
    AppStep(title: 'Details'),
    AppStep(title: 'Confirm'),
  ];

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool _validateStep() {
    final ok = _formKeys[_step].currentState!.validate();
    if (_step == 1) {
      // AppRadioGroup reports errors through errorText (no FormField).
      setState(() => _planError = _plan.isEmpty ? 'Choose a plan' : null);
      return ok && _planError == null;
    }
    return ok;
  }

  Future<void> _next() async {
    if (!_validateStep()) return;
    if (_step < _steps.length - 1) {
      setState(() => _step++);
      return;
    }
    await AppLoadingOverlay.runWithLoading(
      context,
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
      message: 'Creating account…',
    );
    if (!mounted) return;
    await showAppAlertDialog(
      context,
      title: 'Welcome, $_name!',
      message: 'Your ${_plan.toUpperCase()} account for $_email is ready.',
      intent: AppIntent.success,
      confirmLabel: 'Go to dashboard',
    );
    if (mounted) context.go(DemoRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Create account'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppStepProgress(
              steps: _steps,
              currentStep: _step,
              // Allow jumping back to completed steps only.
              onStepTapped: (i) {
                if (i < _step) setState(() => _step = i);
              },
            ),
          ),
          const AppDivider(spacing: 0),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: IndexedStack(
                    index: _step,
                    children: [_accountStep(), _detailsStep(), _confirmStep()],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  if (_step > 0)
                    AppButton(
                      label: 'Back',
                      variant: AppButtonVariant.outlined,
                      leadingIcon: Icons.arrow_back,
                      onPressed: () => setState(() => _step--),
                    ),
                  const Spacer(),
                  AppButton(
                    label: _step == _steps.length - 1
                        ? 'Create account'
                        : 'Next',
                    trailingIcon: _step == _steps.length - 1
                        ? Icons.check
                        : Icons.arrow_forward,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountStep() {
    return Form(
      key: _formKeys[0],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Full name',
            isRequired: true,
            prefixIcon: const Icon(Icons.person_outline),
            onChanged: (v) => _name = v,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Email',
            isRequired: true,
            validator: AppValidators.email(),
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.email_outlined),
            onChanged: (v) => _email = v,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPasswordField(
            controller: _password,
            isRequired: true,
            showStrengthIndicator: true,
            validator: AppValidators.minLength(8),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPasswordField(
            label: 'Confirm password',
            isRequired: true,
            validator: AppValidators.match(() => _password.text),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField.multiline(
            label: 'Short bio',
            hint: 'Tell us about yourself',
            maxLength: 160,
            onChanged: (v) => _bio = v,
          ),
        ],
      ),
    );
  }

  Widget _detailsStep() {
    final now = DateTime.now();
    return Form(
      key: _formKeys[1],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDropdown<String>(
            label: 'Country',
            isRequired: true,
            value: _country,
            prefixIcon: const Icon(Icons.public),
            items: const [
              AppDropdownItem(value: 'IN', label: 'India'),
              AppDropdownItem(value: 'US', label: 'United States'),
              AppDropdownItem(value: 'GB', label: 'United Kingdom'),
              AppDropdownItem(value: 'SG', label: 'Singapore'),
            ],
            onChanged: (v) => setState(() => _country = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppDatePickerField(
            label: 'Date of birth',
            isRequired: true,
            value: _birthday,
            firstDate: DateTime(now.year - 100),
            lastDate: DateTime(now.year - 13, now.month, now.day),
            onChanged: (v) => setState(() => _birthday = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTimePickerField(
            label: 'Best time to contact you',
            value: _contactTime,
            onChanged: (v) => setState(() => _contactTime = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppRadioGroup<String>(
            label: 'Plan',
            isRequired: true,
            value: _plan,
            errorText: _planError,
            onChanged: (v) => setState(() => _plan = v),
            options: const [
              AppRadioOption(
                value: 'free',
                label: 'Free',
                subtitle: 'Up to 3 projects',
              ),
              AppRadioOption(
                value: 'pro',
                label: 'Pro',
                subtitle: '\$9 / month',
              ),
              AppRadioOption(
                value: 'team',
                label: 'Team',
                subtitle: 'Coming soon',
                enabled: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSlider(
            label: 'Years of experience',
            value: _experience,
            max: 10,
            divisions: 10,
            valueFormatter: (v) => v >= 10 ? '10+' : '${v.round()}',
            onChanged: (v) => setState(() => _experience = v),
          ),
          AppRangeSlider(
            label: 'Monthly budget',
            values: _budget,
            max: 1000,
            divisions: 20,
            valueFormatter: (v) => '\$${v.round()}',
            onChanged: (v) => setState(() => _budget = v),
          ),
        ],
      ),
    );
  }

  Widget _confirmStep() {
    return Form(
      key: _formKeys[2],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            variant: AppCardVariant.outlined,
            title: 'Review',
            child: Column(
              children: [
                AppListTile(dense: true, title: 'Name', trailing: Text(_name)),
                AppListTile(
                  dense: true,
                  title: 'Email',
                  trailing: Text(_email),
                ),
                AppListTile(
                  dense: true,
                  title: 'Plan',
                  trailing: AppBadge(
                    label: _plan.toUpperCase(),
                    intent: AppIntent.info,
                  ),
                ),
                AppListTile(
                  dense: true,
                  title: 'Bio',
                  subtitle: _bio.isEmpty ? '—' : _bio,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCheckboxFormField(
            label: 'I accept the terms and privacy policy',
            isRequired: true,
            requiredMessage: 'You must accept the terms to continue',
            value: _acceptTerms,
            onChanged: (v) => setState(() => _acceptTerms = v),
          ),
          AppCheckbox(
            label: 'Send me product news',
            value: _newsletter,
            onChanged: (v) => setState(() => _newsletter = v ?? false),
          ),
        ],
      ),
    );
  }
}

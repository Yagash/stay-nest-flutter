import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/forms/app_checkbox.dart';
import '../../../shared/widgets/forms/app_checkbox_form_field.dart';
import '../../../shared/widgets/forms/app_date_picker_field.dart';
import '../../../shared/widgets/forms/app_dropdown.dart';
import '../../../shared/widgets/forms/app_password_field.dart';
import '../../../shared/widgets/forms/app_radio_group.dart';
import '../../../shared/widgets/forms/app_range_slider.dart';
import '../../../shared/widgets/forms/app_search_field.dart';
import '../../../shared/widgets/forms/app_slider.dart';
import '../../../shared/widgets/forms/app_text_field.dart';
import '../../../shared/widgets/forms/app_time_picker_field.dart';
import '../../../shared/widgets/forms/app_validators.dart';
import '../gallery_layout.dart';

const _countries = [
  AppDropdownItem(value: 'in', label: 'India', icon: Icons.flag_outlined),
  AppDropdownItem(
    value: 'us',
    label: 'United States',
    icon: Icons.flag_outlined,
  ),
  AppDropdownItem(
    value: 'uk',
    label: 'United Kingdom',
    icon: Icons.flag_outlined,
  ),
  AppDropdownItem(value: 'de', label: 'Germany', icon: Icons.flag_outlined),
];

const _plans = [
  AppRadioOption(value: 'free', label: 'Free', subtitle: 'Basic features'),
  AppRadioOption(value: 'pro', label: 'Pro', subtitle: r'$9 / month'),
  AppRadioOption(value: 'team', label: 'Team', subtitle: r'$29 / month'),
];

/// Gallery section demoing every form component (items 62-72): a complete
/// validated sign-up form, standalone variants, disabled states and
/// per-field customization.
class FormsGallerySection extends StatefulWidget {
  const FormsGallerySection({super.key});

  @override
  State<FormsGallerySection> createState() => _FormsGallerySectionState();
}

class _FormsGallerySectionState extends State<FormsGallerySection> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _bio = TextEditingController();

  String? _country;
  String _plan = 'free';
  DateTime? _birthDate;
  TimeOfDay? _callTime;
  double _experience = 3;
  RangeValues _budget = const RangeValues(20, 60);
  bool _newsletter = true;
  bool _terms = false;

  // Standalone demos.
  String _searchQuery = '';
  int _searchCalls = 0;
  bool? _tristate;
  String _horizontalPlan = 'pro';
  double _volume = 40;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _age, _password, _confirm, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please fix the errors in the form')),
        );
      return;
    }
    final loc = MaterialLocalizations.of(context);
    final values = <String, String>{
      'Name': _name.text,
      'Email': _email.text,
      'Phone': _phone.text,
      'Age': _age.text,
      'Password': '•' * _password.text.length,
      'Bio': _bio.text.isEmpty ? '—' : _bio.text,
      'Country': _countries.firstWhere((c) => c.value == _country).label,
      'Plan': _plans.firstWhere((p) => p.value == _plan).label,
      'Birth date': _birthDate == null
          ? '—'
          : loc.formatMediumDate(_birthDate!),
      'Call time': _callTime == null ? '—' : loc.formatTimeOfDay(_callTime!),
      'Experience': '${_experience.round()} years',
      'Budget': '\$${_budget.start.round()} – \$${_budget.end.round()}',
      'Newsletter': _newsletter ? 'Yes' : 'No',
      'Terms accepted': _terms ? 'Yes' : 'No',
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign-up submitted'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final e in values.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text.rich(
                    TextSpan(
                      text: '${e.key}: ',
                      style: context.textStyles.labelLarge,
                      children: [
                        TextSpan(
                          text: e.value,
                          style: context.textStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _reset() {
    for (final c in [_name, _email, _phone, _age, _password, _confirm, _bio]) {
      c.clear();
    }
    setState(() {
      _country = null;
      _plan = 'free';
      _birthDate = null;
      _callTime = null;
      _experience = 3;
      _budget = const RangeValues(20, 60);
      _newsletter = true;
      _terms = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.lg);
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GalleryGroup(
          title: 'Sign-up form',
          description:
              'Every form component inside a Form with validation. Submit '
              'shows the collected values; Reset clears everything.',
          children: [
            GalleryItem(
              title: 'Create account',
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Full name',
                        controller: _name,
                        isRequired: true,
                        prefixIcon: const Icon(Icons.person_outline),
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        validator: AppValidators.minLength(2),
                      ),
                      gap,
                      AppTextField(
                        label: 'Email',
                        hint: 'name@example.com',
                        controller: _email,
                        isRequired: true,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.email_outlined),
                        autofillHints: const [AutofillHints.email],
                        validator: AppValidators.email(),
                      ),
                      gap,
                      AppTextField(
                        label: 'Phone',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.phone_outlined),
                        helperText: 'Optional. Digits with optional +',
                        autofillHints: const [AutofillHints.telephoneNumber],
                        validator: AppValidators.phone(),
                      ),
                      gap,
                      AppTextField(
                        label: 'Age',
                        controller: _age,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.compose([
                          AppValidators.numeric(),
                          AppValidators.pattern(
                            RegExp(r'^(1[89]|[2-9]\d)$'),
                            message: 'Must be between 18 and 99',
                          ),
                        ]),
                      ),
                      gap,
                      AppPasswordField(
                        controller: _password,
                        isRequired: true,
                        showStrengthIndicator: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        helperText: 'At least 8 characters',
                        validator: AppValidators.minLength(8),
                      ),
                      gap,
                      AppPasswordField(
                        label: 'Confirm password',
                        controller: _confirm,
                        isRequired: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: AppValidators.match(
                          () => _password.text,
                          message: 'Passwords do not match',
                        ),
                      ),
                      gap,
                      AppTextField.multiline(
                        label: 'Bio',
                        hint: 'Tell us about yourself',
                        controller: _bio,
                        maxLength: 200,
                        validator: AppValidators.maxLength(200),
                      ),
                      gap,
                      AppDropdown<String>(
                        label: 'Country',
                        hint: 'Choose a country',
                        isRequired: true,
                        value: _country,
                        items: _countries,
                        onChanged: (v) => setState(() => _country = v),
                      ),
                      gap,
                      AppRadioGroup<String>(
                        label: 'Plan',
                        isRequired: true,
                        value: _plan,
                        options: _plans,
                        onChanged: (v) => setState(() => _plan = v),
                      ),
                      gap,
                      AppDatePickerField(
                        label: 'Date of birth',
                        isRequired: true,
                        value: _birthDate,
                        firstDate: DateTime(1900),
                        lastDate: now,
                        validator: (d) =>
                            d != null &&
                                d.isAfter(
                                  DateTime(now.year - 18, now.month, now.day),
                                )
                            ? 'You must be at least 18'
                            : null,
                        onChanged: (d) => setState(() => _birthDate = d),
                      ),
                      gap,
                      AppTimePickerField(
                        label: 'Preferred call time',
                        value: _callTime,
                        onChanged: (t) => setState(() => _callTime = t),
                      ),
                      gap,
                      AppSlider(
                        label: 'Years of experience',
                        value: _experience,
                        max: 20,
                        divisions: 20,
                        valueFormatter: (v) => '${v.round()} yrs',
                        onChanged: (v) => setState(() => _experience = v),
                      ),
                      AppRangeSlider(
                        label: 'Monthly budget',
                        values: _budget,
                        max: 100,
                        divisions: 20,
                        valueFormatter: (v) => '\$${v.round()}',
                        onChanged: (r) => setState(() => _budget = r),
                      ),
                      AppCheckbox(
                        label: 'Subscribe to newsletter',
                        subtitle: 'One email per month, no spam',
                        value: _newsletter,
                        onChanged: (v) =>
                            setState(() => _newsletter = v ?? false),
                      ),
                      AppCheckboxFormField(
                        label: 'I accept the terms and conditions',
                        isRequired: true,
                        value: _terms,
                        onChanged: (v) => setState(() => _terms = v),
                      ),
                      gap,
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          OutlinedButton(
                            onPressed: _reset,
                            child: const Text('Reset'),
                          ),
                          FilledButton(
                            onPressed: _submit,
                            child: const Text('Submit'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Field variants',
          children: [
            GalleryItem(
              title: 'AppSearchField (debounced)',
              description: 'onChanged fires 400 ms after typing stops.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSearchField(
                    hint: 'Search components',
                    debounce: const Duration(milliseconds: 400),
                    onChanged: (q) => setState(() {
                      _searchQuery = q;
                      _searchCalls++;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _searchQuery.isEmpty
                        ? 'No query (debounced calls: $_searchCalls)'
                        : 'Searching for "$_searchQuery" '
                              '(debounced calls: $_searchCalls)',
                    style: context.textStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const GalleryItem(
              title: 'Text field states',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'With helper and suffix',
                    helperText: 'Helper text explains the field',
                    suffixIcon: Icon(Icons.info_outline),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: 'Read-only',
                    initialValue: 'Cannot be edited',
                    readOnly: true,
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: 'Max length 20',
                    maxLength: 20,
                    hint: 'Counter shown below',
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppTextField.multiline(
                    label: 'Multiline with free counter',
                    hint: 'Grows from 3 to 6 lines',
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Checkbox & radio variants',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCheckbox(
                    label: 'Tristate checkbox (${_tristate ?? 'null'})',
                    tristate: true,
                    value: _tristate,
                    onChanged: (v) => setState(() => _tristate = v),
                  ),
                  AppRadioGroup<String>(
                    label: 'Horizontal radio group',
                    axis: Axis.horizontal,
                    value: _horizontalPlan,
                    options: _plans,
                    onChanged: (v) => setState(() => _horizontalPlan = v),
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Continuous slider without divisions',
              child: AppSlider(
                label: 'Volume',
                value: _volume,
                max: 100,
                valueFormatter: (v) => '${v.round()}%',
                onChanged: (v) => setState(() => _volume = v),
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Disabled',
          children: [
            GalleryItem(
              title: 'Every field disabled',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppTextField(
                    label: 'Text field',
                    initialValue: 'Disabled value',
                    enabled: false,
                  ),
                  gap,
                  const AppPasswordField(enabled: false),
                  gap,
                  const AppSearchField(enabled: false),
                  gap,
                  const AppTextField.multiline(
                    label: 'Multiline',
                    enabled: false,
                  ),
                  gap,
                  AppDropdown<String>(
                    label: 'Dropdown',
                    value: 'in',
                    items: _countries,
                    enabled: false,
                    onChanged: (_) {},
                  ),
                  gap,
                  AppDatePickerField(
                    label: 'Date',
                    value: DateTime(2026, 1, 1),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    enabled: false,
                  ),
                  gap,
                  const AppTimePickerField(
                    label: 'Time',
                    value: TimeOfDay(hour: 9, minute: 30),
                    enabled: false,
                  ),
                  AppCheckbox(
                    label: 'Checkbox',
                    value: true,
                    enabled: false,
                    onChanged: (_) {},
                  ),
                  AppRadioGroup<String>(
                    label: 'Radio group',
                    value: 'pro',
                    options: _plans,
                    enabled: false,
                    onChanged: (_) {},
                  ),
                  AppSlider(
                    label: 'Slider',
                    value: 0.4,
                    enabled: false,
                    onChanged: (_) {},
                  ),
                  AppRangeSlider(
                    label: 'Range slider',
                    values: const RangeValues(0.2, 0.7),
                    enabled: false,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Customization',
          description:
              'Component-level overrides: fill color, border radius, padding, '
              'slider and checkbox colors.',
          children: [
            GalleryItem(
              title: 'Overrides',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Pill shaped, tinted',
                    fillColor: context.colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.lg,
                    ),
                  ),
                  gap,
                  AppSearchField(
                    hint: 'Square search',
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    fillColor: context.colors.tertiaryContainer,
                  ),
                  gap,
                  AppDropdown<String>(
                    label: 'Rounded dropdown',
                    value: 'uk',
                    items: _countries,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    fillColor: context.semantic.infoContainer,
                    onChanged: (_) {},
                  ),
                  AppCheckbox(
                    label: 'Success colored checkbox',
                    value: true,
                    activeColor: context.semantic.success,
                    checkColor: context.semantic.onSuccess,
                    onChanged: (_) {},
                  ),
                  AppSlider(
                    label: 'Warning slider',
                    value: _volume,
                    max: 100,
                    activeColor: context.semantic.warning,
                    thumbColor: context.semantic.warning,
                    onChanged: (v) => setState(() => _volume = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

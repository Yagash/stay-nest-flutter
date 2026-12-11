import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';

/// Settings: real global theme controls plus typical preference widgets.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push = true;
  bool _email = false;
  bool _biometrics = true;
  double _fontScale = 1.0;
  String _language = 'English';

  Future<void> _pickLanguage() async {
    final picked = await showAppActionSheet<String>(
      context,
      title: 'Language',
      actions: [
        for (final lang in ['English', 'தமிழ்', 'हिन्दी', 'Español'])
          AppBottomSheetAction(
            label: lang,
            value: lang,
            icon: lang == _language ? Icons.check : null,
          ),
      ],
    );
    if (picked != null) setState(() => _language = picked);
  }

  Future<void> _clearCache() async {
    await AppLoadingOverlay.runWithLoading(
      context,
      () => Future<void>.delayed(const Duration(milliseconds: 800)),
      message: 'Clearing cache…',
    );
    if (!mounted) return;
    showAppSnackBar(context, 'Cache cleared', intent: AppIntent.success);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeScope.watch(context);

    return Scaffold(
      appBar: const AppHeader(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _Section(
            title: 'Appearance',
            children: [
              AppRadioGroup<ThemeMode>(
                label: 'Theme mode',
                axis: Axis.horizontal,
                value: theme.mode,
                onChanged: theme.setMode,
                options: const [
                  AppRadioOption(value: ThemeMode.system, label: 'System'),
                  AppRadioOption(value: ThemeMode.light, label: 'Light'),
                  AppRadioOption(value: ThemeMode.dark, label: 'Dark'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppSlider(
                label: 'Preview text size',
                value: _fontScale,
                min: 0.8,
                max: 1.4,
                divisions: 6,
                valueFormatter: (v) => '${(v * 100).round()}%',
                onChanged: (v) => setState(() => _fontScale = v),
              ),
              Text(
                'The quick brown fox jumps over the lazy dog.',
                textScaler: TextScaler.linear(_fontScale),
              ),
            ],
          ),
          _Section(
            title: 'Notifications',
            children: [
              AppSwitch(
                label: 'Push notifications',
                subtitle: 'Orders, messages and offers',
                value: _push,
                onChanged: (v) => setState(() => _push = v),
              ),
              AppSwitch(
                label: 'Email digest',
                subtitle: 'Requires push notifications',
                value: _email,
                enabled: _push,
                onChanged: (v) => setState(() => _email = v),
              ),
            ],
          ),
          _Section(
            title: 'Account',
            children: [
              AppSwitch(
                label: 'Biometric login',
                value: _biometrics,
                onChanged: (v) => setState(() => _biometrics = v),
              ),
              AppListTile(
                leading: const Icon(Icons.language),
                title: 'Language',
                subtitle: _language,
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickLanguage,
              ),
              AppListTile(
                leading: const Icon(Icons.cleaning_services_outlined),
                title: 'Clear cache',
                trailing: const AppTooltip(
                  message: 'Frees about 24 MB',
                  child: Icon(Icons.info_outline),
                ),
                onTap: _clearCache,
              ),
              AppListTile(
                leading: const Icon(Icons.restart_alt),
                title: 'Reset appearance',
                onTap: () {
                  theme.reset();
                  AppToast.show(context, 'Theme reset to defaults');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppCard(
        variant: AppCardVariant.outlined,
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Success / warning / info / error colors, attached to ThemeData as an
/// extension so they switch with light/dark like the built-in ColorScheme.
///
/// Read with `context.semantic.success` (see theme_extensions.dart).
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
  });

  factory AppSemanticColors.fromScheme(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    ColorScheme tone(Color c) =>
        ColorScheme.fromSeed(seedColor: c, brightness: scheme.brightness);
    final s = tone(dark ? AppColors.successDark : AppColors.success);
    final w = tone(dark ? AppColors.warningDark : AppColors.warning);
    final i = tone(dark ? AppColors.infoDark : AppColors.info);
    return AppSemanticColors(
      success: dark ? AppColors.successDark : AppColors.success,
      onSuccess: dark ? Colors.black : Colors.white,
      successContainer: s.primaryContainer,
      onSuccessContainer: s.onPrimaryContainer,
      warning: dark ? AppColors.warningDark : AppColors.warning,
      onWarning: dark ? Colors.black : Colors.white,
      warningContainer: w.primaryContainer,
      onWarningContainer: w.onPrimaryContainer,
      info: dark ? AppColors.infoDark : AppColors.info,
      onInfo: dark ? Colors.black : Colors.white,
      infoContainer: i.primaryContainer,
      onInfoContainer: i.onPrimaryContainer,
      error: scheme.error,
      onError: scheme.onError,
      errorContainer: scheme.errorContainer,
      onErrorContainer: scheme.onErrorContainer,
    );
  }

  final Color success, onSuccess, successContainer, onSuccessContainer;
  final Color warning, onWarning, warningContainer, onWarningContainer;
  final Color info, onInfo, infoContainer, onInfoContainer;
  final Color error, onError, errorContainer, onErrorContainer;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppSemanticColors(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      info: l(info, other.info),
      onInfo: l(onInfo, other.onInfo),
      infoContainer: l(infoContainer, other.infoContainer),
      onInfoContainer: l(onInfoContainer, other.onInfoContainer),
      error: l(error, other.error),
      onError: l(onError, other.onError),
      errorContainer: l(errorContainer, other.errorContainer),
      onErrorContainer: l(onErrorContainer, other.onErrorContainer),
    );
  }
}

/// The four semantic intents used by alerts, badges, toasts, etc.
enum AppIntent { info, success, warning, error }

/// Resolved colors for one [AppIntent].
class IntentColors {
  const IntentColors(this.main, this.onMain, this.container, this.onContainer);
  final Color main, onMain, container, onContainer;
}

extension AppSemanticColorsX on AppSemanticColors {
  IntentColors forIntent(AppIntent intent) => switch (intent) {
    AppIntent.info => IntentColors(
      info,
      onInfo,
      infoContainer,
      onInfoContainer,
    ),
    AppIntent.success => IntentColors(
      success,
      onSuccess,
      successContainer,
      onSuccessContainer,
    ),
    AppIntent.warning => IntentColors(
      warning,
      onWarning,
      warningContainer,
      onWarningContainer,
    ),
    AppIntent.error => IntentColors(
      error,
      onError,
      errorContainer,
      onErrorContainer,
    ),
  };
}

extension AppIntentIcon on AppIntent {
  IconData get icon => switch (this) {
    AppIntent.info => Icons.info_outline,
    AppIntent.success => Icons.check_circle_outline,
    AppIntent.warning => Icons.warning_amber_rounded,
    AppIntent.error => Icons.error_outline,
  };
}

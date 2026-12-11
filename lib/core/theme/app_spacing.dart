import 'package:flutter/material.dart';

/// Spacing scale. Use these instead of raw numbers in padding/gaps.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Minimum touch target recommended by Material / WCAG.
  static const double minTouchTarget = 48;
}

/// Corner radius tokens.
class AppRadius {
  AppRadius._();

  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double xxl = 24;
  static const double pill = 999;

  static BorderRadius circular(double r) => BorderRadius.circular(r);
}

/// Elevation tokens.
class AppElevation {
  AppElevation._();

  static const double none = 0;
  static const double low = 1;
  static const double medium = 3;
  static const double high = 6;
  static const double overlay = 12;
}

/// Shadow tokens. Shadow color comes from the theme so it adapts to dark mode.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> small(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.12),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> medium(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.16),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> large(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.20),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}

/// Animation durations.
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration toast = Duration(seconds: 3);
}

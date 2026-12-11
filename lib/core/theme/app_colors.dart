import 'package:flutter/material.dart';

/// Single source of truth for raw colors — all taken from the StayNest logo.
///
/// Widgets should NOT use these directly — read them through
/// `Theme.of(context).colorScheme` or `context.semantic` so they follow
/// light / dark mode. These constants only feed [AppTheme].
///
/// The palette is fixed to the brand; users can switch light / dark mode
/// but not the colours.
class AppColors {
  AppColors._();

  /// Navy — "Stay" wordmark, roof and tagline. Primary colour.
  static const Color brandNavy = Color(0xFF002A5E);

  /// Orange — "Nest" wordmark, window and chimney. Secondary / accent.
  static const Color brandOrange = Color(0xFFFC6A00);

  /// Leaf green — the leaves on the nest. Tertiary colour.
  static const Color brandLeaf = Color(0xFF5E8C0C);

  // Semantic colors (not part of Material's ColorScheme), tuned to sit with
  // the brand palette. Warning is amber so it isn't confused with the
  // brand orange.
  static const Color success = Color(0xFF3D7A0E); // deeper logo leaf
  static const Color warning = Color(0xFFB45309);
  static const Color info = Color(0xFF1D58B0); // brighter logo navy
  // Error comes from ColorScheme.error.

  static const Color successDark = Color(0xFF9CCB5A);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color infoDark = Color(0xFF8BABE0);
}

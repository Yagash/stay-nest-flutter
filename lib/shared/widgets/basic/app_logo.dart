import 'package:flutter/material.dart';

/// Which StayNest logo artwork to show.
enum AppLogoVariant {
  /// House-in-nest mark + "StayNest / PG BOOKING" wordmark.
  full,

  /// House-in-nest mark only (tight spaces, collapsed headers).
  mark,

  /// Rounded app-icon tile (splash, about screens).
  appIcon,
}

/// The StayNest brand logo.
///
/// The full logo swaps to a white-wordmark version in dark mode so the navy
/// text stays readable.
///
/// ```dart
/// const AppLogo(height: 48)
/// const AppLogo(variant: AppLogoVariant.mark, height: 32)
/// ```
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.variant = AppLogoVariant.full,
    this.height = 40,
  });

  final AppLogoVariant variant;
  final double height;

  static const _full = 'assets/images/staynest_logo.png';
  static const _fullDark = 'assets/images/staynest_logo_dark.png';
  static const _mark = 'assets/images/staynest_icon.png';
  static const _appIcon = 'assets/images/staynest_app_icon.png';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final asset = switch (variant) {
      AppLogoVariant.full => dark ? _fullDark : _full,
      AppLogoVariant.mark => _mark,
      AppLogoVariant.appIcon => _appIcon,
    };
    return Semantics(
      label: 'StayNest',
      image: true,
      child: Image.asset(
        asset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_semantic_colors.dart';

/// Short-hands so widgets can write `context.colors.primary`
/// instead of `Theme.of(context).colorScheme.primary`.
extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ??
      AppSemanticColors.fromScheme(colors);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

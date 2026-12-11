import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_semantic_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Builds ThemeData from the StayNest logo palette. Every component theme is
/// configured here once, so individual widgets don't need to style
/// themselves.
class AppTheme {
  AppTheme._();

  static ThemeData light() => build(Brightness.light);
  static ThemeData dark() => build(Brightness.dark);

  /// Brand colour scheme:
  /// * primary = logo navy, secondary = logo orange, tertiary = logo leaf.
  /// * Containers, surfaces and outlines come from Material 3 tonal palettes
  ///   of those colours, so they are light tints in light mode and deep
  ///   tones in dark mode.
  /// * In dark mode the navy is too dark to read on a dark background, so
  ///   primary uses a lighter tone of the same navy hue.
  static ColorScheme brandScheme(Brightness brightness) {
    ColorScheme tonal(Color c) => ColorScheme.fromSeed(
      seedColor: c,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
    );
    final navy = tonal(AppColors.brandNavy);
    final orange = tonal(AppColors.brandOrange);
    final leaf = tonal(AppColors.brandLeaf);
    final isLight = brightness == Brightness.light;

    return navy.copyWith(
      primary: isLight ? AppColors.brandNavy : navy.primary,
      onPrimary: isLight ? Colors.white : navy.onPrimary,
      secondary: AppColors.brandOrange,
      onSecondary: Colors.white,
      secondaryContainer: orange.primaryContainer,
      onSecondaryContainer: orange.onPrimaryContainer,
      tertiary: isLight ? AppColors.brandLeaf : leaf.primary,
      onTertiary: isLight ? Colors.white : leaf.onPrimary,
      tertiaryContainer: leaf.primaryContainer,
      onTertiaryContainer: leaf.onPrimaryContainer,
    );
  }

  static ThemeData build(Brightness brightness) {
    final scheme = brandScheme(brightness);
    final radiusMd = BorderRadius.circular(AppRadius.md);
    final radiusLg = BorderRadius.circular(AppRadius.lg);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppTextStyles.fontFamily,
      textTheme: AppTextStyles.textTheme(),
      scaffoldBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [AppSemanticColors.fromScheme(scheme)],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceTint,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.medium,
      ),
      cardTheme: CardThemeData(
        elevation: AppElevation.low,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radiusLg),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: AppSpacing.lg,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(borderRadius: radiusMd),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(
            color: scheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 12),
        waitDuration: const Duration(milliseconds: 400),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
        circularTrackColor: scheme.primaryContainer,
      ),
    );
  }
}

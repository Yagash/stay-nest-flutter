import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Visual emphasis of an [AppButton].
enum AppButtonVariant { primary, secondary, outlined, text, destructive }

/// Corner style of an [AppButton].
enum AppButtonShape { rounded, rectangular, pill }

/// Height / padding / icon size preset of an [AppButton].
enum AppButtonSize {
  small(height: 40, horizontalPadding: AppSpacing.md, iconSize: 18),
  medium(height: 48, horizontalPadding: AppSpacing.lg, iconSize: 20),
  large(height: 56, horizontalPadding: AppSpacing.xl, iconSize: 24);

  const AppButtonSize({
    required this.height,
    required this.horizontalPadding,
    required this.iconSize,
  });

  /// Visual height (the tap target is always padded to at least 48).
  final double height;
  final double horizontalPadding;
  final double iconSize;

  TextStyle? textStyle(TextTheme t) => switch (this) {
    AppButtonSize.small => t.labelMedium,
    AppButtonSize.medium => t.labelLarge,
    AppButtonSize.large => t.titleSmall,
  };
}

/// The single configurable button of the design system.
///
/// Covers primary / secondary / outlined / text / destructive variants,
/// three shapes, three sizes, leading/trailing icons, loading and disabled
/// states, plus an icon-only form via [AppButton.icon].
///
/// ```dart
/// AppButton(
///   label: 'Save',
///   leadingIcon: Icons.save,
///   isLoading: saving,
///   onPressed: onSave, // null => disabled
/// )
///
/// AppButton.icon(
///   icon: Icons.favorite,
///   tooltip: 'Like',
///   variant: AppButtonVariant.secondary,
///   onPressed: onLike,
/// )
/// ```
class AppButton extends StatelessWidget {
  /// A text button with optional leading/trailing icons.
  const AppButton({
    super.key,
    required String this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.shape = AppButtonShape.rounded,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
    this.width,
    this.height,
    this.radius,
    this.backgroundColor,
    this.foregroundColor,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : icon = null,
       tooltip = null;

  /// An icon-only (square / circular) button. [tooltip] is required for
  /// accessibility and doubles as the semantic label.
  const AppButton.icon({
    super.key,
    required IconData this.icon,
    required String this.tooltip,
    required this.onPressed,
    this.variant = AppButtonVariant.secondary,
    this.shape = AppButtonShape.pill,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.radius,
    this.backgroundColor,
    this.foregroundColor,
    this.focusNode,
    this.autofocus = false,
  }) : label = null,
       leadingIcon = null,
       trailingIcon = null,
       expand = false,
       width = null,
       height = null,
       semanticLabel = null;

  final String? label;
  final IconData? icon;
  final String? tooltip;

  /// Called on tap. `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonShape shape;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  /// Shows a spinner in place of the content (width is preserved) and
  /// ignores taps.
  final bool isLoading;

  /// Stretch to the full available width.
  final bool expand;

  /// Fixed width / height overrides.
  final double? width;
  final double? height;

  /// Corner radius override (wins over [shape]).
  final double? radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Overrides the label announced by screen readers.
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  bool get _isIconOnly => icon != null;

  @override
  Widget build(BuildContext context) {
    final style = AppButtonStyle.resolve(
      context,
      variant: variant,
      shape: shape,
      size: size,
      iconOnly: _isIconOnly,
      isLoading: isLoading,
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      width: width,
      height: height,
    );
    final fg = AppButtonStyle.foregroundFor(
      context,
      variant,
      foregroundColor,
      enabled: onPressed != null || isLoading,
    );

    Widget content = _isIconOnly
        ? Icon(icon, size: size.iconSize)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: size.iconSize),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(trailingIcon, size: size.iconSize),
              ],
            ],
          );

    if (isLoading) {
      final spinner = size.iconSize;
      content = Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: content,
          ),
          SizedBox.square(
            dimension: spinner,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
              backgroundColor: Colors.transparent,
            ),
          ),
        ],
      );
    }

    final callback = isLoading ? null : onPressed;
    Widget button = switch (variant) {
      AppButtonVariant.primary ||
      AppButtonVariant.secondary ||
      AppButtonVariant.destructive => FilledButton(
        onPressed: callback,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: callback,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: callback,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        child: content,
      ),
    };

    if (isLoading) {
      final base = semanticLabel ?? label ?? tooltip ?? '';
      button = Semantics(
        button: true,
        enabled: false,
        label: base.isEmpty ? 'Loading' : '$base, loading',
        excludeSemantics: true,
        child: button,
      );
    } else if (semanticLabel != null) {
      button = Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: button,
      );
    }

    if (_isIconOnly) {
      button = Tooltip(message: tooltip!, child: button);
    }
    if (expand) {
      button = SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

/// Shared style resolution for [AppButton] (text and icon-only forms) so the
/// variant/size/shape logic lives in one place.
abstract final class AppButtonStyle {
  /// Background color for a [variant], honouring an override.
  static Color backgroundFor(
    BuildContext context,
    AppButtonVariant variant,
    Color? override,
  ) {
    if (override != null) return override;
    final c = context.colors;
    return switch (variant) {
      AppButtonVariant.primary => c.primary,
      AppButtonVariant.secondary => c.secondaryContainer,
      AppButtonVariant.destructive => c.error,
      AppButtonVariant.outlined || AppButtonVariant.text => Colors.transparent,
    };
  }

  /// Foreground (text/icon) color for a [variant], honouring an override.
  static Color foregroundFor(
    BuildContext context,
    AppButtonVariant variant,
    Color? override, {
    bool enabled = true,
  }) {
    final c = context.colors;
    if (!enabled) return c.onSurface.withValues(alpha: 0.38);
    if (override != null) return override;
    return switch (variant) {
      AppButtonVariant.primary => c.onPrimary,
      AppButtonVariant.secondary => c.onSecondaryContainer,
      AppButtonVariant.destructive => c.onError,
      AppButtonVariant.outlined || AppButtonVariant.text => c.primary,
    };
  }

  /// Builds the complete [ButtonStyle].
  static ButtonStyle resolve(
    BuildContext context, {
    required AppButtonVariant variant,
    required AppButtonShape shape,
    required AppButtonSize size,
    bool iconOnly = false,
    bool isLoading = false,
    double? radius,
    Color? backgroundColor,
    Color? foregroundColor,
    double? width,
    double? height,
  }) {
    final c = context.colors;
    final bg = backgroundFor(context, variant, backgroundColor);
    final fg = foregroundFor(context, variant, foregroundColor);
    final disabledFg = c.onSurface.withValues(alpha: 0.38);
    final disabledBg = bg == Colors.transparent
        ? Colors.transparent
        : c.onSurface.withValues(alpha: 0.12);
    final isFilledLike =
        variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.secondary ||
        variant == AppButtonVariant.destructive;

    // A loading button is technically disabled (no callback) but keeps its
    // enabled colors so it doesn't flash grey.
    bool disabled(Set<WidgetState> s) =>
        !isLoading && s.contains(WidgetState.disabled);

    final r =
        radius ??
        switch (shape) {
          AppButtonShape.rounded => AppRadius.md,
          AppButtonShape.rectangular => AppRadius.none,
          AppButtonShape.pill => AppRadius.pill,
        };
    final h = height ?? size.height;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => disabled(s) ? disabledBg : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => disabled(s) ? disabledFg : fg,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (s) => disabled(s) ? disabledFg : fg,
      ),
      overlayColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.pressed)) return fg.withValues(alpha: 0.12);
        if (s.contains(WidgetState.focused)) return fg.withValues(alpha: 0.12);
        if (s.contains(WidgetState.hovered)) return fg.withValues(alpha: 0.08);
        return null;
      }),
      side: variant == AppButtonVariant.outlined
          ? WidgetStateProperty.resolveWith(
              (s) => BorderSide(
                color: disabled(s)
                    ? c.onSurface.withValues(alpha: 0.12)
                    : (foregroundColor ?? c.outline),
              ),
            )
          : null,
      elevation: const WidgetStatePropertyAll(AppElevation.none),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)),
      ),
      padding: WidgetStatePropertyAll(
        iconOnly
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(
                horizontal: isFilledLike || variant == AppButtonVariant.outlined
                    ? size.horizontalPadding
                    : size.horizontalPadding - AppSpacing.xs,
              ),
      ),
      minimumSize: WidgetStatePropertyAll(Size(iconOnly ? h : h * 1.5, h)),
      fixedSize: iconOnly
          ? WidgetStatePropertyAll(Size.square(h))
          : (width != null || height != null)
          ? WidgetStatePropertyAll(
              Size(width ?? double.infinity, height ?? double.infinity),
            )
          : null,
      iconSize: WidgetStatePropertyAll(size.iconSize),
      textStyle: WidgetStatePropertyAll(
        size
            .textStyle(context.textStyles)
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      alignment: Alignment.center,
    );
  }
}

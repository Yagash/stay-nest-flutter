import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

enum _AppBadgeKind { status, count, dot }

/// A small badge in one of three forms:
///
/// * **status** (default constructor) — a pill label in intent colors,
///   or neutral when [intent] is null.
/// * **count** ([AppBadge.count]) — a number capped at [max] ("99+"),
///   hidden at zero unless [showZero].
/// * **dot** ([AppBadge.dot]) — a small indicator dot.
///
/// Count and dot badges can wrap a [child] (icon, avatar…) and are then
/// positioned at its top-right corner; without a child they stand alone.
///
/// ```dart
/// AppBadge(label: 'Active', intent: AppIntent.success)
/// AppBadge.count(count: 120, child: Icon(Icons.mail_outline))
/// AppBadge.dot(child: AppAvatar(name: 'Ada Lovelace'))
/// ```
class AppBadge extends StatelessWidget {
  /// A status pill, e.g. "Active" in success colors. Neutral if [intent]
  /// is null.
  const AppBadge({
    super.key,
    required String this.label,
    this.intent,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.radius,
    this.semanticLabel,
  }) : _kind = _AppBadgeKind.status,
       count = 0,
       max = 99,
       showZero = false,
       child = null,
       isVisible = true;

  /// A numeric badge. Displays "`max`+" when [count] exceeds [max].
  const AppBadge.count({
    super.key,
    required this.count,
    this.max = 99,
    this.showZero = false,
    this.child,
    this.intent,
    this.backgroundColor,
    this.foregroundColor,
    this.semanticLabel,
  }) : _kind = _AppBadgeKind.count,
       label = null,
       icon = null,
       radius = null,
       isVisible = true;

  /// A dot indicator.
  const AppBadge.dot({
    super.key,
    this.child,
    this.isVisible = true,
    this.intent,
    this.backgroundColor,
    this.semanticLabel,
  }) : _kind = _AppBadgeKind.dot,
       label = null,
       icon = null,
       count = 0,
       max = 99,
       showZero = false,
       foregroundColor = null,
       radius = null;

  final _AppBadgeKind _kind;
  final String? label;
  final IconData? icon;
  final int count;
  final int max;
  final bool showZero;
  final bool isVisible;
  final Widget? child;

  /// Semantic intent; null = neutral (status) or error colors (count/dot).
  final AppIntent? intent;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? radius;

  /// Overrides what screen readers announce.
  final String? semanticLabel;

  /// Text shown by a count badge, e.g. `"99+"`.
  String get countText => count > max ? '$max+' : '$count';

  @override
  Widget build(BuildContext context) {
    return switch (_kind) {
      _AppBadgeKind.status => _buildStatus(context),
      _ => _buildIndicator(context),
    };
  }

  Widget _buildStatus(BuildContext context) {
    final c = context.colors;
    final IntentColors? ic = intent == null
        ? null
        : context.semantic.forIntent(intent!);
    final bg = backgroundColor ?? ic?.container ?? c.surfaceContainerHighest;
    final fg = foregroundColor ?? ic?.onContainer ?? c.onSurfaceVariant;
    final style = context.textStyles.labelMedium?.copyWith(color: fg);
    return Semantics(
      label: semanticLabel,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius ?? AppRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: style?.fontSize, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label!,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(BuildContext context) {
    final ic = intent == null ? null : context.semantic.forIntent(intent!);
    final bg = backgroundColor ?? ic?.main ?? context.colors.error;
    final fg = foregroundColor ?? ic?.onMain ?? context.colors.onError;
    final isCount = _kind == _AppBadgeKind.count;
    final visible = isCount ? (count > 0 || showZero) : isVisible;

    final badge = Badge(
      isLabelVisible: visible,
      backgroundColor: bg,
      textColor: fg,
      textStyle: context.textStyles.labelSmall,
      label: isCount ? Text(countText) : null,
      child: child,
    );

    final announce =
        semanticLabel ??
        (isCount
            ? (visible ? '$countText notifications' : null)
            : (visible ? 'New' : null));
    if (child == null) {
      if (!visible) return const SizedBox.shrink();
      return Semantics(label: announce, container: true, child: badge);
    }
    return Semantics(label: announce, child: badge);
  }
}

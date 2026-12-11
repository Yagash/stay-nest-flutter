import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Basic placeholder shapes for [AppSkeleton].
enum AppSkeletonShape { line, rect, circle }

enum _SkeletonLayout { single, listTile, paragraph }

/// A shimmering placeholder shown while content loads.
///
/// Use a single [shape], or one of the composite helpers
/// ([AppSkeleton.listTile], [AppSkeleton.paragraph]). Pass [child] together
/// with [isLoading] to swap between the skeleton and the real content.
/// The shimmer is disabled when `MediaQuery.disableAnimations` is set.
///
/// ```dart
/// AppSkeleton.listTile(
///   isLoading: state.isLoading,
///   child: ListTile(title: Text(user.name)),
/// )
/// ```
class AppSkeleton extends StatefulWidget {
  /// A single [shape] placeholder.
  const AppSkeleton({
    super.key,
    this.shape = AppSkeletonShape.line,
    this.width,
    this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : _layout = _SkeletonLayout.single,
       lines = 1,
       showAvatar = false;

  /// A text-line placeholder.
  const AppSkeleton.line({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : shape = AppSkeletonShape.line,
       _layout = _SkeletonLayout.single,
       lines = 1,
       showAvatar = false;

  /// A rectangular (image / card) placeholder.
  const AppSkeleton.rect({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : shape = AppSkeletonShape.rect,
       _layout = _SkeletonLayout.single,
       lines = 1,
       showAvatar = false;

  /// A circular (avatar) placeholder of diameter [size].
  const AppSkeleton.circle({
    super.key,
    double size = AppSpacing.xxxl,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : shape = AppSkeletonShape.circle,
       width = size,
       height = size,
       borderRadius = null,
       _layout = _SkeletonLayout.single,
       lines = 1,
       showAvatar = false;

  /// Composite: avatar + [lines] text lines, like a [ListTile].
  const AppSkeleton.listTile({
    super.key,
    this.lines = 2,
    this.showAvatar = true,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : shape = AppSkeletonShape.line,
       width = null,
       height = null,
       borderRadius = null,
       _layout = _SkeletonLayout.listTile;

  /// Composite: a block of [lines] text lines, the last one shorter.
  const AppSkeleton.paragraph({
    super.key,
    this.lines = 3,
    this.baseColor,
    this.highlightColor,
    this.isLoading = true,
    this.child,
    this.semanticLabel = 'Loading',
  }) : shape = AppSkeletonShape.line,
       width = null,
       height = null,
       borderRadius = null,
       showAvatar = false,
       _layout = _SkeletonLayout.paragraph;

  /// Shape for single placeholders.
  final AppSkeletonShape shape;

  /// Width (null = fill available width).
  final double? width;

  /// Height (defaults depend on [shape]).
  final double? height;

  /// Corner radius override.
  final BorderRadius? borderRadius;

  /// Placeholder base color override.
  final Color? baseColor;

  /// Shimmer highlight color override.
  final Color? highlightColor;

  /// When false and [child] is given, [child] is shown instead.
  final bool isLoading;

  /// Real content to show once loaded.
  final Widget? child;

  /// Screen-reader label while loading.
  final String semanticLabel;

  /// Number of text lines for composites.
  final int lines;

  /// Whether [AppSkeleton.listTile] shows a leading circle.
  final bool showAvatar;

  final _SkeletonLayout _layout;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _reduceMotion = false;

  bool get _showSkeleton => widget.isLoading || widget.child == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AppSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final shouldAnimate = _showSkeleton && !_reduceMotion;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = _reduceMotion ? Duration.zero : AppDurations.medium;
    return AnimatedSwitcher(
      duration: duration,
      child: _showSkeleton
          ? KeyedSubtree(
              key: const ValueKey('skeleton'),
              child: _buildSkeleton(context),
            )
          : KeyedSubtree(key: const ValueKey('content'), child: widget.child!),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final base = widget.baseColor ?? context.colors.surfaceContainerHighest;
    final highlight =
        widget.highlightColor ?? context.colors.surfaceContainerLow;

    final shapes = switch (widget._layout) {
      _SkeletonLayout.single => _box(
        context,
        widget.shape,
        width: widget.width,
        height: widget.height,
        radius: widget.borderRadius,
        color: base,
      ),
      _SkeletonLayout.listTile => _listTile(context, base),
      _SkeletonLayout.paragraph => _paragraph(context, base),
    };

    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: _reduceMotion
            ? shapes
            : AnimatedBuilder(
                animation: _controller,
                child: shapes,
                builder: (context, child) => ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [base, highlight, base],
                    stops: const [0.25, 0.5, 0.75],
                    transform: _SlideGradient(_controller.value),
                  ).createShader(bounds),
                  child: child,
                ),
              ),
      ),
    );
  }

  Widget _box(
    BuildContext context,
    AppSkeletonShape shape, {
    double? width,
    double? height,
    BorderRadius? radius,
    required Color color,
  }) {
    final textHeight =
        (context.textStyles.bodyMedium?.fontSize ?? AppSpacing.md) *
        MediaQuery.textScalerOf(context).scale(1);
    final resolvedHeight = switch (shape) {
      AppSkeletonShape.line => height ?? textHeight,
      AppSkeletonShape.rect => height ?? AppSpacing.xxxl * 2,
      AppSkeletonShape.circle => height ?? width ?? AppSpacing.xxxl,
    };
    final isCircle = shape == AppSkeletonShape.circle;
    return Container(
      width: isCircle ? (width ?? resolvedHeight) : (width ?? double.infinity),
      height: resolvedHeight,
      decoration: BoxDecoration(
        color: color,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle
            ? null
            : radius ??
                  BorderRadius.circular(
                    shape == AppSkeletonShape.line
                        ? AppRadius.sm
                        : AppRadius.md,
                  ),
      ),
    );
  }

  Widget _paragraph(BuildContext context, Color base) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : _fallbackWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.lines; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _box(
                context,
                AppSkeletonShape.line,
                width: i == widget.lines - 1 && widget.lines > 1
                    ? maxW * 0.6
                    : null,
                color: base,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _listTile(BuildContext context, Color base) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          if (widget.showAvatar) ...[
            _box(
              context,
              AppSkeletonShape.circle,
              width: AppSpacing.xxl + AppSpacing.sm,
              color: base,
            ),
            const SizedBox(width: AppSpacing.lg),
          ],
          Expanded(child: _paragraph(context, base)),
        ],
      ),
    );
  }
}

/// Fallback width used when a paragraph skeleton is laid out unbounded.
const double _fallbackWidth = AppSpacing.xxxl * 5;

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.percent);

  final double percent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (percent * 2 - 1), 0, 0);
  }
}

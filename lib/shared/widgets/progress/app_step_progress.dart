import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// One step of an [AppStepProgress].
@immutable
class AppStep {
  const AppStep({required this.title, this.subtitle});

  final String title;
  final String? subtitle;
}

/// Visual state of a step.
enum AppStepState { completed, current, upcoming, error }

/// A step indicator ("1 — 2 — 3") showing completed steps with a check,
/// the current step highlighted, error steps in the error color and upcoming
/// steps outlined. Horizontal or vertical.
///
/// Horizontal layout scrolls sideways when the steps don't fit, so it never
/// overflows on narrow screens.
///
/// ```dart
/// AppStepProgress(
///   steps: const [AppStep(title: 'Cart'), AppStep(title: 'Shipping'),
///                 AppStep(title: 'Payment')],
///   currentStep: 1,
///   onStepTapped: (i) => setState(() => step = i),
/// )
/// ```
class AppStepProgress extends StatelessWidget {
  const AppStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.axis = Axis.horizontal,
    this.onStepTapped,
    this.errorSteps = const {},
    this.activeColor,
    this.completedColor,
    this.inactiveColor,
    this.errorColor,
    this.indicatorSize,
    this.minStepWidth,
  });

  final List<AppStep> steps;

  /// 0-based index of the current step. Steps before it are completed.
  /// Use `steps.length` to mark everything completed.
  final int currentStep;
  final Axis axis;

  /// When set, steps become tappable.
  final ValueChanged<int>? onStepTapped;

  /// Indexes of steps to show in the error state.
  final Set<int> errorSteps;

  /// Current step color. Defaults to `primary`.
  final Color? activeColor;

  /// Completed step + connector color. Defaults to `primary`.
  final Color? completedColor;

  /// Upcoming step + connector color. Defaults to `outline` / `outlineVariant`.
  final Color? inactiveColor;

  /// Error step color. Defaults to `error`.
  final Color? errorColor;

  /// Diameter of the step circle. Defaults to [AppSpacing.xxl].
  final double? indicatorSize;

  /// Minimum width per step in horizontal mode before it starts scrolling.
  /// Defaults to `AppSpacing.xxxl * 2` (scaled with text size).
  final double? minStepWidth;

  /// State for step [index].
  AppStepState stateOf(int index) {
    if (errorSteps.contains(index)) return AppStepState.error;
    if (index < currentStep) return AppStepState.completed;
    if (index == currentStep) return AppStepState.current;
    return AppStepState.upcoming;
  }

  String _semantic(int i) {
    final state = switch (stateOf(i)) {
      AppStepState.completed => 'completed',
      AppStepState.current => 'current step',
      AppStepState.upcoming => 'not started',
      AppStepState.error => 'error',
    };
    return 'Step ${i + 1} of ${steps.length}: ${steps[i].title}, $state';
  }

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    return axis == Axis.horizontal ? _horizontal(context) : _vertical(context);
  }

  Color _connectorColor(BuildContext context, bool done) => done
      ? (completedColor ?? context.colors.primary)
      : (inactiveColor ?? context.colors.outlineVariant);

  Widget _tappable(BuildContext context, int i, Widget child) {
    final tap = onStepTapped;
    return Semantics(
      button: tap != null,
      selected: i == currentStep,
      label: _semantic(i),
      excludeSemantics: true,
      child: tap == null
          ? child
          : InkWell(
              onTap: () => tap(i),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: child,
              ),
            ),
    );
  }

  Widget _texts(BuildContext context, int i, TextAlign align) {
    final state = stateOf(i);
    final c = context.colors;
    final titleColor = switch (state) {
      AppStepState.error => errorColor ?? c.error,
      AppStepState.upcoming => c.onSurfaceVariant,
      _ => c.onSurface,
    };
    final cross = align == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      children: [
        Text(
          steps[i].title,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.labelLarge?.copyWith(
            color: titleColor,
            fontWeight: state == AppStepState.current ? FontWeight.w700 : null,
          ),
        ),
        if (steps[i].subtitle != null)
          Text(
            steps[i].subtitle!,
            textAlign: align,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _horizontal(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final minW = scaler.scale(minStepWidth ?? AppSpacing.xxxl * 2);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            !constraints.maxWidth.isFinite ||
            constraints.maxWidth >= minW * steps.length;
        final items = [
          for (var i = 0; i < steps.length; i++)
            _tappable(
              context,
              i,
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: i == 0
                              ? const SizedBox.shrink()
                              : _Connector(
                                  axis: Axis.horizontal,
                                  color: _connectorColor(
                                    context,
                                    i <= currentStep,
                                  ),
                                ),
                        ),
                        _StepIndicator(
                          index: i,
                          state: stateOf(i),
                          size: indicatorSize,
                          activeColor: activeColor,
                          completedColor: completedColor,
                          inactiveColor: inactiveColor,
                          errorColor: errorColor,
                        ),
                        Expanded(
                          child: i == steps.length - 1
                              ? const SizedBox.shrink()
                              : _Connector(
                                  axis: Axis.horizontal,
                                  color: _connectorColor(
                                    context,
                                    i < currentStep,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: _texts(context, i, TextAlign.center),
                    ),
                  ],
                ),
              ),
            ),
        ];
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final item in items) Expanded(child: item)],
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items) SizedBox(width: minW, child: item),
            ],
          ),
        );
      },
    );
  }

  Widget _vertical(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          _tappable(
            context,
            i,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      _StepIndicator(
                        index: i,
                        state: stateOf(i),
                        size: indicatorSize,
                        activeColor: activeColor,
                        completedColor: completedColor,
                        inactiveColor: inactiveColor,
                        errorColor: errorColor,
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                            ),
                            child: _Connector(
                              axis: Axis.vertical,
                              color: _connectorColor(context, i < currentStep),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: AppSpacing.xs,
                        bottom: i < steps.length - 1
                            ? AppSpacing.xl
                            : AppSpacing.xs,
                      ),
                      child: _texts(context, i, TextAlign.start),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.axis, required this.color});

  final Axis axis;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const t = AppSpacing.xxs;
    return Center(
      child: Container(
        width: axis == Axis.horizontal ? double.infinity : t,
        height: axis == Axis.horizontal ? t : double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.index,
    required this.state,
    this.size,
    this.activeColor,
    this.completedColor,
    this.inactiveColor,
    this.errorColor,
  });

  final int index;
  final AppStepState state;
  final double? size;
  final Color? activeColor;
  final Color? completedColor;
  final Color? inactiveColor;
  final Color? errorColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = size ?? AppSpacing.xxl;
    final (Color bg, Color fg, Color border) = switch (state) {
      AppStepState.completed => (
        completedColor ?? c.primary,
        c.onPrimary,
        completedColor ?? c.primary,
      ),
      AppStepState.current => (
        activeColor ?? c.primary,
        c.onPrimary,
        activeColor ?? c.primary,
      ),
      AppStepState.error => (
        errorColor ?? c.error,
        c.onError,
        errorColor ?? c.error,
      ),
      AppStepState.upcoming => (
        Colors.transparent,
        c.onSurfaceVariant,
        inactiveColor ?? c.outline,
      ),
    };
    final Widget content = switch (state) {
      AppStepState.completed => Icon(Icons.check, size: d * 0.6, color: fg),
      AppStepState.error => Icon(Icons.priority_high, size: d * 0.6, color: fg),
      _ => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${index + 1}',
          style: context.textStyles.labelMedium?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    };
    return AnimatedContainer(
      duration: AppDurations.medium,
      width: d,
      height: d,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: AppSpacing.xxs),
        boxShadow: state == AppStepState.current
            ? [
                BoxShadow(
                  color: border.withValues(alpha: 0.3),
                  spreadRadius: AppSpacing.xs,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: content,
    );
  }
}

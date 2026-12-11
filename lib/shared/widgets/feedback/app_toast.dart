import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/utils/responsive.dart';

/// Where an [AppToast] appears on screen.
enum AppToastPosition { top, bottom }

/// A lightweight, auto-dismissing notification drawn in the root [Overlay].
///
/// Only one toast is visible at a time: showing a new one replaces the old.
/// Tapping the toast dismisses it early.
///
/// ```dart
/// AppToast.show(
///   context,
///   'Copied to clipboard',
///   intent: AppIntent.success,
///   position: AppToastPosition.top,
/// );
/// ```
class AppToast {
  AppToast._();

  static OverlayEntry? _current;

  /// Whether a toast is currently on screen.
  static bool get isShowing => _current?.mounted ?? false;

  /// Shows [message] as a toast, replacing any visible toast.
  static void show(
    BuildContext context,
    String message, {
    AppIntent intent = AppIntent.info,
    Duration duration = AppDurations.toast,
    AppToastPosition position = AppToastPosition.bottom,
    IconData? icon,
    bool showIcon = true,
    Color? backgroundColor,
    Color? foregroundColor,
    BorderRadius? borderRadius,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _AppToastView(
        message: message,
        intent: intent,
        duration: duration,
        position: position,
        icon: showIcon ? (icon ?? intent.icon) : null,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        borderRadius: borderRadius,
        onDismissed: () => _remove(entry),
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  /// Immediately removes the visible toast, if any.
  static void dismiss() {
    final entry = _current;
    if (entry != null) _remove(entry);
  }

  static void _remove(OverlayEntry entry) {
    if (_current == entry) _current = null;
    if (entry.mounted) entry.remove();
  }
}

class _AppToastView extends StatefulWidget {
  const _AppToastView({
    required this.message,
    required this.intent,
    required this.duration,
    required this.position,
    required this.icon,
    required this.onDismissed,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
  });

  final String message;
  final AppIntent intent;
  final Duration duration;
  final AppToastPosition position;
  final IconData? icon;
  final VoidCallback onDismissed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;

  @override
  State<_AppToastView> createState() => _AppToastViewState();
}

class _AppToastViewState extends State<_AppToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _close);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.duration = Duration.zero;
    }
    if (!_controller.isAnimating && _controller.value == 0 && !_closing) {
      _controller.forward();
    }
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semantic.forIntent(widget.intent);
    final bg = widget.backgroundColor ?? colors.main;
    final fg = widget.foregroundColor ?? colors.onMain;
    final isTop = widget.position == AppToastPosition.top;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return Positioned(
      left: 0,
      right: 0,
      top: isTop ? 0 : null,
      bottom: isTop ? null : 0,
      child: SafeArea(
        top: isTop,
        bottom: !isTop,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Align(
            alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
            child: FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0, isTop ? -0.5 : 0.5),
                  end: Offset.zero,
                ).animate(curved),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Breakpoints.tablet,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    button: true,
                    hint: 'Tap to dismiss',
                    child: Material(
                      color: bg,
                      elevation: AppElevation.high,
                      borderRadius:
                          widget.borderRadius ??
                          BorderRadius.circular(AppRadius.lg),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _close,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.icon != null) ...[
                                  Icon(widget.icon, color: fg),
                                  const SizedBox(width: AppSpacing.md),
                                ],
                                Flexible(
                                  child: Text(
                                    widget.message,
                                    style: context.textStyles.bodyMedium
                                        ?.copyWith(color: fg),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

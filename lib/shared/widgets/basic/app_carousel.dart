import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A horizontally swiping carousel with optional auto-play and tappable dot
/// indicators.
///
/// Auto-play pauses while the user drags, is disabled when the platform
/// requests reduced motion (`MediaQuery.disableAnimations`) and its timer is
/// cancelled on dispose.
///
/// ```dart
/// AppCarousel(
///   height: 200,
///   itemCount: banners.length,
///   autoPlay: true,
///   viewportFraction: 0.9,
///   itemBuilder: (context, i) => AppNetworkImage(url: banners[i]),
///   onPageChanged: (i) => debugPrint('page $i'),
/// )
/// ```
class AppCarousel extends StatefulWidget {
  const AppCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 200,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.showIndicators = true,
    this.onPageChanged,
    this.viewportFraction = 1,
    this.initialPage = 0,
    this.loop = true,
    this.itemSpacing,
    this.radius,
    this.indicatorColor,
    this.activeIndicatorColor,
    this.semanticLabel,
  }) : assert(viewportFraction > 0 && viewportFraction <= 1);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double height;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final bool showIndicators;
  final ValueChanged<int>? onPageChanged;
  final double viewportFraction;
  final int initialPage;

  /// Auto-play wraps from the last item back to the first.
  final bool loop;

  /// Horizontal gap between items. Defaults to [AppSpacing.sm] when
  /// [viewportFraction] < 1, else 0.
  final double? itemSpacing;
  final double? radius;
  final Color? indicatorColor;
  final Color? activeIndicatorColor;
  final String? semanticLabel;

  @override
  State<AppCarousel> createState() => _AppCarouselState();
}

class _AppCarouselState extends State<AppCarousel> {
  late PageController _controller;
  late int _page;
  Timer? _timer;
  bool _userDragging = false;

  @override
  void initState() {
    super.initState();
    _page = widget.itemCount == 0
        ? 0
        : widget.initialPage.clamp(0, widget.itemCount - 1);
    _controller = PageController(
      initialPage: _page,
      viewportFraction: widget.viewportFraction,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimer();
  }

  @override
  void didUpdateWidget(AppCarousel old) {
    super.didUpdateWidget(old);
    if (old.viewportFraction != widget.viewportFraction) {
      final c = PageController(
        initialPage: _page,
        viewportFraction: widget.viewportFraction,
      );
      _controller.dispose();
      _controller = c;
    }
    if (old.autoPlay != widget.autoPlay ||
        old.autoPlayInterval != widget.autoPlayInterval ||
        old.itemCount != widget.itemCount) {
      _syncTimer();
    }
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (widget.autoPlay &&
        !_reduceMotion &&
        !_userDragging &&
        widget.itemCount > 1) {
      _timer = Timer.periodic(widget.autoPlayInterval, (_) => _next());
    }
  }

  void _next() {
    if (!mounted || !_controller.hasClients) return;
    final last = widget.itemCount - 1;
    if (_page >= last && !widget.loop) return;
    _goTo(_page >= last ? 0 : _page + 1);
  }

  void _goTo(int page) {
    if (!_controller.hasClients) return;
    if (_reduceMotion) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: AppDurations.slow,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _userDragging = true;
      _syncTimer();
    } else if (n is ScrollEndNotification && _userDragging) {
      _userDragging = false;
      _syncTimer();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final gap =
        widget.itemSpacing ??
        (widget.viewportFraction < 1 ? AppSpacing.sm : 0.0);
    final r = widget.radius ?? AppRadius.lg;

    final pager = SizedBox(
      height: widget.height,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.itemCount,
          onPageChanged: (i) {
            setState(() => _page = i);
            widget.onPageChanged?.call(i);
          },
          itemBuilder: (context, i) => Padding(
            padding: EdgeInsets.symmetric(horizontal: gap / 2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r),
              child: widget.itemBuilder(context, i),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pager,
          if (widget.showIndicators && widget.itemCount > 1)
            _Indicators(
              count: widget.itemCount,
              current: _page,
              onTap: _goTo,
              color: widget.indicatorColor,
              activeColor: widget.activeIndicatorColor,
            ),
        ],
      ),
    );
  }
}

class _Indicators extends StatelessWidget {
  const _Indicators({
    required this.count,
    required this.current,
    required this.onTap,
    this.color,
    this.activeColor,
  });

  final int count;
  final int current;
  final ValueChanged<int> onTap;
  final Color? color;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final inactive = color ?? context.colors.outlineVariant;
    final active = activeColor ?? context.colors.primary;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == current,
            label: 'Go to slide ${i + 1} of $count',
            excludeSemantics: true,
            onTap: () => onTap(i),
            child: InkResponse(
              key: ValueKey('app-carousel-dot-$i'),
              onTap: () => onTap(i),
              radius: AppSpacing.lg,
              child: SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    width: i == current ? AppSpacing.xl : AppSpacing.sm,
                    height: AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: i == current ? active : inactive,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

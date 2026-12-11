import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_image_placeholder.dart';

/// A full-screen image viewer: pinch to zoom, double-tap to toggle zoom,
/// swipe between [images], close button and a "2 / 5" page counter.
///
/// Usually opened with [AppImageViewer.open]:
///
/// ```dart
/// AppImageViewer.open(
///   context,
///   images: ['https://example.com/a.jpg', const AssetImage('img/b.png')],
///   initialIndex: 1,
///   heroTags: ['img-a', 'img-b'], // optional
/// );
/// ```
class AppImageViewer extends StatefulWidget {
  const AppImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.heroTags,
    this.semanticLabels,
    this.backgroundColor,
    this.foregroundColor,
    this.maxScale = 4,
    this.doubleTapScale = 2.5,
    this.onClose,
  });

  /// Images to show (an empty list renders an empty viewer).
  final List<ImageProvider> images;
  final int initialIndex;

  /// Optional hero tags, one per image, for a shared-element transition.
  final List<Object>? heroTags;

  /// Optional per-image descriptions for screen readers.
  final List<String>? semanticLabels;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double maxScale;
  final double doubleTapScale;

  /// Called by the close button; defaults to `Navigator.maybePop`.
  final VoidCallback? onClose;

  /// Converts `String` urls to [NetworkImage]; passes [ImageProvider]s
  /// through.
  static ImageProvider providerFor(Object image) => switch (image) {
    final ImageProvider p => p,
    final String url => NetworkImage(url),
    _ => throw ArgumentError.value(
      image,
      'image',
      'Must be an ImageProvider or a URL String',
    ),
  };

  /// Pushes the viewer as a full-screen route.
  static Future<void> open(
    BuildContext context, {
    required List<Object> images,
    int initialIndex = 0,
    List<Object>? heroTags,
    List<String>? semanticLabels,
  }) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierLabel: 'Image viewer',
        transitionDuration: AppDurations.medium,
        reverseTransitionDuration: AppDurations.fast,
        pageBuilder: (_, _, _) => AppImageViewer(
          images: images.map(providerFor).toList(),
          initialIndex: initialIndex,
          heroTags: heroTags,
          semanticLabels: semanticLabels,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<AppImageViewer> createState() => _AppImageViewerState();
}

class _AppImageViewerState extends State<AppImageViewer> {
  late final PageController _controller;
  late int _index;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.images.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.images.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = widget.backgroundColor ?? c.scrim;
    // Both of these are light tones in their respective schemes, giving
    // good contrast on the (dark) scrim background.
    final fg =
        widget.foregroundColor ??
        (context.isDark ? c.onSurface : c.onInverseSurface);
    final count = widget.images.length;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: count,
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            onPageChanged: (i) => setState(() {
              _index = i;
              _zoomed = false;
            }),
            itemBuilder: (context, i) => _ZoomableImage(
              image: widget.images[i],
              heroTag: widget.heroTags != null && i < widget.heroTags!.length
                  ? widget.heroTags![i]
                  : null,
              semanticLabel:
                  widget.semanticLabels != null &&
                      i < widget.semanticLabels!.length
                  ? widget.semanticLabels![i]
                  : 'Image ${i + 1} of $count',
              maxScale: widget.maxScale,
              doubleTapScale: widget.doubleTapScale,
              onZoomChanged: (z) {
                if (z != _zoomed) setState(() => _zoomed = z);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close',
                    color: fg,
                    icon: const Icon(Icons.close),
                    onPressed:
                        widget.onClose ??
                        () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  if (count > 1)
                    Semantics(
                      liveRegion: true,
                      label: 'Image ${_index + 1} of $count',
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Text(
                          '${_index + 1} / $count',
                          style: context.textStyles.titleMedium?.copyWith(
                            color: fg,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({
    required this.image,
    required this.semanticLabel,
    required this.maxScale,
    required this.doubleTapScale,
    required this.onZoomChanged,
    this.heroTag,
  });

  final ImageProvider image;
  final Object? heroTag;
  final String semanticLabel;
  final double maxScale;
  final double doubleTapScale;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage>
    with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  )..addListener(_onAnimate);
  Animation<Matrix4>? _matrixAnim;
  Offset _tapPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_reportZoom);
  }

  void _onAnimate() {
    final a = _matrixAnim;
    if (a != null) _transform.value = a.value;
  }

  void _reportZoom() {
    widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01);
  }

  void _toggleZoom() {
    final zoomedIn = _transform.value.getMaxScaleOnAxis() > 1.01;
    final s = widget.doubleTapScale;
    final end = zoomedIn
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(
              -_tapPosition.dx * (s - 1),
              -_tapPosition.dy * (s - 1),
              0,
              1,
            )
            ..scaleByDouble(s, s, 1, 1));
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _transform.value = end;
      return;
    }
    _matrixAnim = Matrix4Tween(
      begin: _transform.value,
      end: end,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward(from: 0);
  }

  @override
  void dispose() {
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget img = Image(
      image: widget.image,
      fit: BoxFit.contain,
      semanticLabel: widget.semanticLabel,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes == null
                    ? null
                    : progress.cumulativeBytesLoaded /
                          progress.expectedTotalBytes!,
              ),
            ),
      errorBuilder: (context, _, _) => const Center(
        child: AppImagePlaceholder(
          icon: Icons.broken_image_outlined,
          label: 'Image unavailable',
          width: AppSpacing.xxxl * 4,
          height: AppSpacing.xxxl * 3,
          radius: AppRadius.lg,
        ),
      ),
    );
    if (widget.heroTag != null) {
      img = Hero(tag: widget.heroTag!, child: img);
    }
    return GestureDetector(
      onDoubleTapDown: (d) => _tapPosition = d.localPosition,
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: widget.maxScale,
        child: SizedBox.expand(child: img),
      ),
    );
  }
}

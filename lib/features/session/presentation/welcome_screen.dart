import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';
import '../state/session_controller.dart';

/// Signed-out entry point (login): logo, "why StayNest" carousel,
/// Continue with Google, and the upcoming phone / WhatsApp OTP options.
/// The router sends the user on to Home once signed in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const headline = 'Find Your Perfect PG, Seamlessly';

  static const _slides = [
    _Slide(
      icon: Icons.home_work_outlined,
      badge: Icons.verified,
      body:
          'Verified PGs only: every PG is reviewed by StayNest before it '
          'appears in the app.',
    ),
    _Slide(
      icon: Icons.bed_outlined,
      badge: Icons.event_available,
      body:
          'Live availability: see which beds are free, room by room and '
          'floor by floor.',
    ),
    _Slide(
      icon: Icons.bedroom_parent_outlined,
      badge: Icons.currency_rupee,
      body:
          'Clear Pricing: Per-bed and whole-room rents with transparent '
          'deposits shown upfront.',
    ),
  ];

  Future<void> _signIn(BuildContext context) async {
    try {
      await SessionScope.read(context).signInWithGoogle();
    } catch (_) {
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        'Google sign-in failed. Please try again.',
        intent: AppIntent.error,
      );
    }
  }

  void _comingSoon(BuildContext context, String what) =>
      showAppSnackBar(context, '$what is coming soon.');

  @override
  Widget build(BuildContext context) {
    final busy = SessionScope.watch(context).isBusy;
    final colors = context.colors;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.surface,
              colors.surface,
              Color.alphaBlend(
                colors.primaryContainer.withValues(alpha: 0.45),
                colors.surface,
              ),
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: AppLogo(height: 64)),
                          const Spacer(),
                          const SizedBox(height: AppSpacing.lg),
                          AppCarousel(
                            // Grows with the text size so slides never clip.
                            height: 196 + 140 * textScale,
                            autoPlay: true,
                            itemCount: _slides.length,
                            semanticLabel: 'Why StayNest',
                            activeIndicatorColor: colors.primary,
                            itemBuilder: (context, i) =>
                                _SlideView(slide: _slides[i]),
                          ),
                          const Spacer(),
                          const SizedBox(height: AppSpacing.xl),
                          _GoogleButton(
                            busy: busy,
                            onPressed: () => _signIn(context),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const _OrDivider(),
                          const SizedBox(height: AppSpacing.lg),
                          _OtpRow(
                            onOtp: () => _comingSoon(
                              context,
                              'Phone / WhatsApp OTP sign-in',
                            ),
                            onPhone: () =>
                                _comingSoon(context, 'Phone sign-in'),
                            onWhatsApp: () =>
                                _comingSoon(context, 'WhatsApp sign-in'),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _LinkLine(
                            parts: [
                              const _Part('Having trouble? '),
                              _Part(
                                'Contact Support',
                                onTap: () =>
                                    _comingSoon(context, 'In-app support'),
                              ),
                              const _Part(' or '),
                              _Part(
                                'Need help?',
                                onTap: () =>
                                    _comingSoon(context, 'The help centre'),
                              ),
                            ],
                            style: context.textStyles.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _LinkLine(
                            parts: [
                              const _Part(
                                'By continuing, you agree to StayNest’s ',
                              ),
                              _Part(
                                'Terms of Service',
                                onTap: () => _comingSoon(
                                  context,
                                  'The Terms of Service page',
                                ),
                              ),
                              const _Part(' and '),
                              _Part(
                                'Privacy Policy',
                                onTap: () => _comingSoon(
                                  context,
                                  'The Privacy Policy page',
                                ),
                              ),
                              const _Part('.'),
                            ],
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({required this.icon, required this.badge, required this.body});

  final IconData icon;
  final IconData badge;
  final String body;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SlideArt(icon: slide.icon, badge: slide.badge),
          const SizedBox(height: AppSpacing.lg),
          Text(
            WelcomeScreen.headline,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Drawn stand-in for an onboarding illustration: a warm "room" tile with
/// the slide's icon, a floating brand badge and a leaf accent.
class _SlideArt extends StatelessWidget {
  const _SlideArt({required this.icon, required this.badge});

  final IconData icon;
  final IconData badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warm = isDark
        ? Color.alphaBlend(
            colors.secondary.withValues(alpha: 0.16),
            colors.surfaceContainerHigh,
          )
        : const Color(0xFFFBE7D3);
    final warmDeep = isDark ? colors.secondary : const Color(0xFFB86B2B);

    return ExcludeSemantics(
      child: SizedBox(
        width: 210,
        height: 160,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Floor shadow.
            Positioned(
              bottom: 4,
              child: Container(
                width: 160,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: colors.primary.withValues(alpha: 0.08),
                ),
              ),
            ),
            // Room tile.
            Transform.rotate(
              angle: -math.pi / 90,
              child: Container(
                width: 148,
                height: 136,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        Colors.white.withValues(alpha: isDark ? 0 : 0.55),
                        warm,
                      ),
                      warm,
                    ],
                  ),
                  border: Border.all(
                    color: warmDeep.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: warmDeep.withValues(alpha: 0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(icon, size: 68, color: warmDeep),
              ),
            ),
            // Brand badge (top right).
            Positioned(
              top: 0,
              right: 6,
              child: _Bubble(
                size: 50,
                background: colors.primaryContainer,
                foreground: colors.primary,
                icon: badge,
              ),
            ),
            // Leaf accent (bottom left).
            Positioned(
              bottom: 16,
              left: 14,
              child: _Bubble(
                size: 36,
                background: colors.tertiaryContainer,
                foreground: colors.tertiary,
                icon: Icons.eco,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.size,
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final double size;
  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: Border.all(color: context.colors.surface, width: 3),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.5, color: foreground),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Brand navy in both modes (dark mode's primary is a light tint).
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? colors.primaryContainer : colors.primary;
    final fg = isDark ? colors.onPrimaryContainer : colors.onPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: context.textStyles.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        child: busy
            ? SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.onPrimary,
                  semanticsLabel: 'Signing in',
                ),
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GoogleGLogo(size: 24),
                  SizedBox(width: AppSpacing.md),
                  Flexible(child: Text('Continue with Google')),
                ],
              ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(child: Divider(color: colors.outlineVariant)),
        ConstrainedBox(
          // Leaves room for the lines and wraps at large text sizes.
          constraints: const BoxConstraints(maxWidth: 200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'or continue with',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Expanded(child: Divider(color: colors.outlineVariant)),
      ],
    );
  }
}

class _OtpRow extends StatelessWidget {
  const _OtpRow({
    required this.onOtp,
    required this.onPhone,
    required this.onWhatsApp,
  });

  final VoidCallback onOtp;
  final VoidCallback onPhone;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(52, 52),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: context.textStyles.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: style,
            onPressed: onOtp,
            // One line like the design: shrinks to fit narrow phones.
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Icon(Icons.smartphone, size: 22),
                  SizedBox(width: AppSpacing.sm),
                  Text('Continue with Phone / WhatsApp OTP'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Tooltip(
          message: 'Sign in with phone',
          child: OutlinedButton(
            style: style,
            onPressed: onPhone,
            child: const Icon(Icons.call_outlined, size: 22),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Tooltip(
          message: 'Sign in with WhatsApp',
          child: OutlinedButton(
            style: style,
            onPressed: onWhatsApp,
            child: WhatsAppGlyph(size: 22, color: colors.onSurface),
          ),
        ),
      ],
    );
  }
}

class _Part {
  const _Part(this.text, {this.onTap});

  final String text;
  final VoidCallback? onTap;
}

/// A centred line of text where some parts are tappable links.
class _LinkLine extends StatelessWidget {
  const _LinkLine({required this.parts, this.style});

  final List<_Part> parts;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = style?.copyWith(color: colors.onSurfaceVariant);
    final link = base?.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w700,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final p in parts)
          if (p.onTap == null)
            Text(p.text, style: base)
          else
            Semantics(
              link: true,
              button: true,
              child: InkWell(
                onTap: p.onTap,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(p.text, style: link),
                ),
              ),
            ),
      ],
    );
  }
}

/// The four-colour Google "G", drawn so no image asset is needed.
class GoogleGLogo extends StatelessWidget {
  const GoogleGLogo({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size + 8,
    height: size + 8,
    padding: const EdgeInsets.all(4),
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
    child: CustomPaint(painter: _GooglePainter()),
  );
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (s - stroke) / 2,
    );
    double deg(double d) => d * math.pi / 180;
    Paint p(int c) => Paint()
      ..color = Color(c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas
      ..drawArc(rect, deg(-40), deg(85), false, p(0xFF4285F4)) // blue
      ..drawArc(rect, deg(45), deg(95), false, p(0xFF34A853)) // green
      ..drawArc(rect, deg(140), deg(80), false, p(0xFFFBBC05)) // yellow
      ..drawArc(rect, deg(220), deg(100), false, p(0xFFEA4335)); // red
    // Crossbar.
    final c = size.center(Offset.zero);
    canvas.drawRect(
      Rect.fromLTRB(
        c.dx,
        c.dy - stroke / 2,
        rect.right + stroke / 2,
        c.dy + stroke / 2,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Outline chat-bubble-with-handset glyph (Material has no WhatsApp icon).
class WhatsAppGlyph extends StatelessWidget {
  const WhatsAppGlyph({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Colors.black;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BubblePainter(c),
        child: Center(
          child: Icon(Icons.call, size: size * 0.45, color: c),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.085;
    final center = size.center(Offset.zero);
    final r = s / 2 - stroke;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    double deg(double d) => d * math.pi / 180;

    // Circle with a gap at the bottom-left for the tail.
    final rect = Rect.fromCircle(center: center, radius: r);
    canvas.drawArc(rect, deg(140), deg(310), false, paint);
    final a = center + Offset(math.cos(deg(140)), math.sin(deg(140))) * r;
    final b = center + Offset(math.cos(deg(90)), math.sin(deg(90))) * r;
    final tip = Offset(center.dx - r * 1.0, center.dy + r * 1.0);
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(b.dx, b.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) => old.color != color;
}

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Text that collapses to [maxLines] with a "Read more" / "Show less" toggle.
///
/// The toggle only appears when the text actually overflows [maxLines] at the
/// current width and text scale. When [maxLines] is null the text is shown in
/// full.
///
/// ```dart
/// AppExpandableText(longText, maxLines: 4)
/// ```
class AppExpandableText extends StatefulWidget {
  const AppExpandableText(
    this.text, {
    super.key,
    this.maxLines = 4,
    this.style,
    this.linkColor,
    this.expandLabel = 'Read more',
    this.collapseLabel = 'Show less',
    this.initiallyExpanded = false,
    this.onExpandedChanged,
  });

  final String text;
  final int? maxLines;
  final TextStyle? style;

  /// Color of the toggle. Defaults to the text color.
  final Color? linkColor;
  final String expandLabel;
  final String collapseLabel;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpandedChanged;

  @override
  State<AppExpandableText> createState() => _AppExpandableTextState();
}

class _AppExpandableTextState extends State<AppExpandableText> {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpandedChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.bodyMedium!.merge(widget.style);
    final maxLines = widget.maxLines;
    if (maxLines == null) return Text(widget.text, style: style);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        final text = Text(
          widget.text,
          style: style,
          maxLines: _expanded ? null : maxLines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        );
        if (!overflows) return text;

        final linkColor = widget.linkColor ?? style.color;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: AppDurations.medium,
              alignment: Alignment.topCenter,
              child: text,
            ),
            TextButton(
              onPressed: _toggle,
              style: TextButton.styleFrom(
                foregroundColor: linkColor,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: Text(
                _expanded ? widget.collapseLabel : widget.expandLabel,
                style: context.textStyles.labelLarge?.copyWith(
                  color: linkColor,
                  decoration: TextDecoration.underline,
                  decorationColor: linkColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

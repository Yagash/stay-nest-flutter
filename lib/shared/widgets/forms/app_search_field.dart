import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_input_decoration.dart';

/// Search input with a debounced [onChanged], a clear button while non-empty
/// and immediate [onSubmitted].
///
/// The debounce timer is cancelled on submit, clear and dispose.
///
/// ```dart
/// AppSearchField(
///   hint: 'Search products',
///   debounce: const Duration(milliseconds: 400),
///   onChanged: (q) => viewModel.search(q),
/// )
/// ```
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.hint = 'Search',
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.debounce = const Duration(milliseconds: 300),
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.clearTooltip = 'Clear search',
    this.fillColor,
    this.borderRadius,
  });

  final String? hint;
  final TextEditingController? controller;

  /// Called with the latest text once typing pauses for [debounce].
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCleared;

  /// Use [Duration.zero] to disable debouncing.
  final Duration debounce;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final String clearTooltip;

  final Color? fillColor;

  /// Defaults to a pill shape.
  final BorderRadius? borderRadius;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _internal;
  TextEditingController get _controller =>
      widget.controller ?? (_internal ??= TextEditingController());
  Timer? _timer;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_syncHasText);
  }

  @override
  void didUpdateWidget(AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internal)?.removeListener(_syncHasText);
      _controller.addListener(_syncHasText);
      _hasText = _controller.text.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_syncHasText);
    _internal?.dispose();
    super.dispose();
  }

  void _syncHasText() {
    final has = _controller.text.isNotEmpty;
    if (has != _hasText && mounted) setState(() => _hasText = has);
  }

  void _handleChanged(String value) {
    _timer?.cancel();
    final cb = widget.onChanged;
    if (cb == null) return;
    if (widget.debounce == Duration.zero) {
      cb(value);
    } else {
      _timer = Timer(widget.debounce, () => cb(value));
    }
  }

  void _handleSubmitted(String value) {
    _timer?.cancel();
    widget.onSubmitted?.call(value);
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _handleChanged,
      onSubmitted: _handleSubmitted,
      decoration: appInputDecoration(
        context,
        hint: widget.hint,
        enabled: widget.enabled,
        fillColor: widget.fillColor,
        borderRadius:
            widget.borderRadius ?? BorderRadius.circular(AppRadius.pill),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _hasText && widget.enabled
            ? IconButton(
                tooltip: widget.clearTooltip,
                onPressed: _clear,
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
  }
}

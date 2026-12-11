import 'package:flutter/material.dart';

/// STATEFUL widget with setState.
/// It owns its own little piece of state (the count) and tells the parent
/// about changes through [onChanged].
class QuantitySelector extends StatefulWidget {
  const QuantitySelector({
    super.key,
    this.initial = 1,
    this.min = 1,
    this.max = 10,
    required this.onChanged,
  });

  final int initial;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<QuantitySelector> {
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = widget.initial; // read constructor values via `widget.`
  }

  void _update(int value) {
    // setState tells Flutter: "my data changed, call build() again".
    setState(() => _count = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          icon: const Icon(Icons.remove),
          // null onPressed = disabled button
          onPressed: _count > widget.min ? () => _update(_count - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('$_count', style: Theme.of(context).textTheme.titleLarge),
        ),
        IconButton.outlined(
          icon: const Icon(Icons.add),
          onPressed: _count < widget.max ? () => _update(_count + 1) : null,
        ),
      ],
    );
  }
}

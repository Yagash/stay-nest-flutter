import 'package:flutter/material.dart';

/// Shared across features, so it lives in shared/ — not inside one feature.
class PriceText extends StatelessWidget {
  const PriceText(this.amount, {super.key, this.style});

  final double amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text('\$${amount.toStringAsFixed(2)}', style: style);
  }
}

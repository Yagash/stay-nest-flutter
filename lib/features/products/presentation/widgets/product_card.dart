import 'package:flutter/material.dart';

import '../../../../shared/widgets/price_text.dart';
import '../../data/product.dart';

/// STATELESS widget: it only displays what it's given.
/// It doesn't decide what happens on tap — the parent passes [onTap].
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(product.name[0])),
        title: Text(product.name),
        subtitle: Text(
          product.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PriceText(product.price),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../shared/widgets/price_text.dart';
import '../../../cart/presentation/cart_badge_button.dart';
import '../../../cart/state/cart_scope.dart';
import '../../data/product_repository.dart';
import '../widgets/quantity_selector.dart';

/// Receives [productId] from the route (/products/:id).
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = const ProductRepository().getById(widget.productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: const [CartBadgeButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            PriceText(product.price, style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(product.description, style: textTheme.bodyLarge),
            const Spacer(),
            Center(
              child: QuantitySelector(
                onChanged: (value) => setState(() => _quantity = value),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Add $_quantity to cart'),
                onPressed: () {
                  // read() = use the cart without rebuilding when it changes.
                  CartScope.read(context).add(product, _quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added $_quantity × ${product.name}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

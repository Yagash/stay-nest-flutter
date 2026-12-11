import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/price_text.dart';
import '../state/cart_scope.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.watch(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Your cart is empty'),
                  const SizedBox(height: 12),
                  // go = replace the whole stack with this location.
                  OutlinedButton(
                    onPressed: () => context.go(DemoRoutes.shop),
                    child: const Text('Browse products'),
                  ),
                ],
              ),
            )
          : ListView(
              children: [
                for (final item in cart.items)
                  ListTile(
                    title: Text(item.product.name),
                    subtitle: Text('Qty ${item.quantity}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PriceText(item.total),
                        IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => cart.remove(item.product.id),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                ListTile(
                  title: const Text('Total'),
                  trailing: PriceText(
                    cart.totalPrice,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
    );
  }
}

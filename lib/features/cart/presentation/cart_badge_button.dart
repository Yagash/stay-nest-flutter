import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../state/cart_scope.dart';

/// Reusable AppBar action. Rebuilds itself when the cart count changes.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = CartScope.watch(context).itemCount;

    return IconButton(
      tooltip: 'Cart',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
      onPressed: () => context.push(DemoRoutes.cart),
    );
  }
}

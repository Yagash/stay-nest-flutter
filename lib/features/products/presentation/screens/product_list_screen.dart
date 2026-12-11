import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../cart/presentation/cart_badge_button.dart';
import '../../../shell/main_drawer.dart';
import '../../data/product.dart';
import '../../data/product_repository.dart';
import '../widgets/product_card.dart';

/// Screen-level local state: the search text. Uses setState.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _repository = const ProductRepository();
  String _query = '';

  List<Product> get _visibleProducts {
    final q = _query.trim().toLowerCase();
    final all = _repository.getAll();
    if (q.isEmpty) return all;
    return all.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Component gallery',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => context.push(AppRoutes.gallery),
          ),
          const CartBadgeButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products match your search'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        // push = add on top of stack, so Back returns here.
                        onTap: () =>
                            context.push(DemoRoutes.productDetail(product.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/foundation.dart';

import '../../products/data/product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;
}

/// APP-WIDE state. setState only works inside one widget; when several
/// screens need the same data (here: the cart), move it into a
/// ChangeNotifier and call notifyListeners() instead of setState.
class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  int get itemCount => _items.values.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => _items.values.fold(0, (sum, i) => sum + i.total);

  void add(Product product, int quantity) {
    final existing = _items[product.id];
    _items[product.id] = CartItem(
      product: product,
      quantity: (existing?.quantity ?? 0) + quantity,
    );
    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

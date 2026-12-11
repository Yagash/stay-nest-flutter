import 'product.dart';

/// The only place screens get product data from.
/// Today it's hard-coded; later you swap this for an HTTP call
/// and no screen has to change.
class ProductRepository {
  const ProductRepository();

  static const _products = [
    Product(
      id: '1',
      name: 'Wireless Mouse',
      description: 'Quiet clicks, 6 month battery.',
      price: 24.99,
    ),
    Product(
      id: '2',
      name: 'Mechanical Keyboard',
      description: 'Hot-swappable switches.',
      price: 89.00,
    ),
    Product(
      id: '3',
      name: 'USB-C Hub',
      description: '7 ports, 100W pass-through.',
      price: 39.50,
    ),
    Product(
      id: '4',
      name: '27" Monitor',
      description: '1440p, 144Hz IPS panel.',
      price: 299.00,
    ),
    Product(
      id: '5',
      name: 'Laptop Stand',
      description: 'Aluminium, adjustable height.',
      price: 45.00,
    ),
  ];

  List<Product> getAll() => _products;

  Product? getById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:state/features/cart/state/cart_controller.dart';
import 'package:state/features/products/data/product.dart';

void main() {
  const mouse = Product(id: '1', name: 'Mouse', description: '', price: 10);

  test('adding the same product twice merges quantities', () {
    final cart = CartController();
    cart.add(mouse, 2);
    cart.add(mouse, 3);

    expect(cart.items, hasLength(1));
    expect(cart.itemCount, 5);
    expect(cart.totalPrice, 50);
  });

  test('remove notifies listeners', () {
    final cart = CartController()..add(mouse, 1);
    var notified = false;
    cart.addListener(() => notified = true);

    cart.remove(mouse.id);

    expect(cart.items, isEmpty);
    expect(notified, isTrue);
  });
}

import 'package:flutter/widgets.dart';

import 'cart_controller.dart';

/// Shares one CartController with every widget below it in the tree.
/// This is what packages like `provider` do under the hood.
class CartScope extends InheritedNotifier<CartController> {
  const CartScope({
    super.key,
    required CartController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Use inside build(): the widget REBUILDS when the cart changes.
  static CartController watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CartScope>()!.notifier!;

  /// Use inside callbacks (onPressed): no rebuild subscription.
  static CartController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CartScope>()!.notifier!;
}

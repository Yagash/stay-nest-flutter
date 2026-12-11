import 'package:flutter/widgets.dart';

import 'theme_controller.dart';

/// Shares the [ThemeController] with the widget tree (same pattern as CartScope).
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>()!.notifier!;

  static ThemeController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ThemeScope>()!.notifier!;
}

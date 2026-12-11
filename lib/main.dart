import 'package:flutter/material.dart';

import 'app.dart';
import 'core/theme/theme_controller.dart';

/// Entry point. Keep this file tiny — it only boots the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = ThemeController();
  await themeController.load(); // restore saved theme before first frame
  runApp(App(themeController: themeController));
}

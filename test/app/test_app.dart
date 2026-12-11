import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/app.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/features/session/state/session_controller.dart';

/// Phone-sized screen (bottom navigation layout).
const phoneSize = Size(400, 860);

/// Pumps the real app at [location] and waits for fake API delays.
///
/// Starts signed in unless [signedIn] is false (then customer routes
/// redirect to Welcome).
///
/// Uses fixed pumps instead of pumpAndSettle because loaders/shimmers
/// animate forever.
Future<ThemeController> pumpAppAt(
  WidgetTester tester,
  String location, {
  Size size = phoneSize,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final theme = ThemeController(storage: InMemoryThemeStorage());
  await tester.pumpWidget(
    App(
      themeController: theme,
      session: signedIn ? SessionController.signedIn() : SessionController(),
      initialLocation: location,
    ),
  );
  await settle(tester);
  return theme;
}

/// Advances time enough for page transitions and fake network calls.
Future<void> settle(
  WidgetTester tester, [
  Duration total = const Duration(milliseconds: 1200),
]) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

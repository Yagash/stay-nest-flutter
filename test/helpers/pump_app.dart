import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';

/// Wraps [child] in a themed MaterialApp + Scaffold for widget tests.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    Brightness brightness = Brightness.light,
  }) {
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.build(brightness),
        home: Scaffold(body: child),
      ),
    );
  }
}

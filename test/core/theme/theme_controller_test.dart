import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';

void main() {
  group('ThemeController', () {
    test('defaults to system mode', () {
      final c = ThemeController(storage: InMemoryThemeStorage());
      expect(c.mode, ThemeMode.system);
    });

    test('setMode notifies once per change', () {
      final c = ThemeController(storage: InMemoryThemeStorage());
      var notified = 0;
      c.addListener(() => notified++);
      c
        ..setMode(ThemeMode.dark)
        ..setMode(ThemeMode.dark);
      expect(notified, 1);
    });

    test('persists and restores the mode', () async {
      final storage = InMemoryThemeStorage();
      ThemeController(storage: storage).setMode(ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);

      final restored = ThemeController(storage: storage);
      await restored.load();
      expect(restored.mode, ThemeMode.dark);
    });

    test('reset restores system mode', () {
      final c = ThemeController(storage: InMemoryThemeStorage())
        ..setMode(ThemeMode.light);
      c.reset();
      expect(c.mode, ThemeMode.system);
    });
  });

  group('brand palette (from the logo)', () {
    test('light theme uses the exact logo colours', () {
      final s = AppTheme.light().colorScheme;
      expect(s.primary, AppColors.brandNavy);
      expect(s.secondary, AppColors.brandOrange);
      expect(s.tertiary, AppColors.brandLeaf);
      expect(s.onPrimary, Colors.white);
    });

    test('containers are light tints in light mode', () {
      final s = AppTheme.light().colorScheme;
      for (final c in [
        s.primaryContainer,
        s.secondaryContainer,
        s.tertiaryContainer,
      ]) {
        expect(c.computeLuminance(), greaterThan(0.5));
      }
    });

    test('dark theme keeps the orange and lightens the navy', () {
      final s = AppTheme.dark().colorScheme;
      expect(s.secondary, AppColors.brandOrange);
      // Navy hue, but light enough to read on a dark surface.
      expect(s.primary.computeLuminance(), greaterThan(0.3));
      expect(
        HSVColor.fromColor(s.primary).hue,
        closeTo(HSVColor.fromColor(AppColors.brandNavy).hue, 25),
      );
    });
  });

  test('both themes expose semantic colors', () {
    for (final t in [AppTheme.light(), AppTheme.dark()]) {
      expect(t.extension<AppSemanticColors>(), isNotNull);
    }
  });
}

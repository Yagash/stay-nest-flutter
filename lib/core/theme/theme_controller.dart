import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'theme_storage.dart';

/// Global theme state. Changing [mode] rebuilds MaterialApp,
/// so every widget reading Theme.of(context) updates automatically.
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeStorage? storage})
    : _storage = storage ?? SharedPrefsThemeStorage();

  final ThemeStorage _storage;

  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  // The palette is fixed to the brand, so both themes are built once.
  static final ThemeData _light = AppTheme.light();
  static final ThemeData _dark = AppTheme.dark();

  ThemeData get lightTheme => _light;
  ThemeData get darkTheme => _dark;

  /// Restores saved preferences. Safe to call before or after runApp.
  Future<void> load() async {
    try {
      _mode = await _storage.loadMode() ?? _mode;
      notifyListeners();
    } catch (_) {
      // Storage unavailable (e.g. in some test hosts) — keep defaults.
    }
  }

  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    _storage.saveMode(mode).ignore();
  }

  void reset() {
    setMode(ThemeMode.system);
  }
}

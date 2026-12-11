import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where theme preferences are saved. An interface so tests can use
/// [InMemoryThemeStorage] instead of real device storage.
abstract interface class ThemeStorage {
  Future<ThemeMode?> loadMode();
  Future<void> saveMode(ThemeMode mode);
}

class SharedPrefsThemeStorage implements ThemeStorage {
  static const _modeKey = 'theme.mode';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<ThemeMode?> loadMode() async {
    final name = (await _prefs).getString(_modeKey);
    return ThemeMode.values.where((m) => m.name == name).firstOrNull;
  }

  @override
  Future<void> saveMode(ThemeMode mode) async =>
      (await _prefs).setString(_modeKey, mode.name);
}

class InMemoryThemeStorage implements ThemeStorage {
  ThemeMode? mode;

  @override
  Future<ThemeMode?> loadMode() async => mode;
  @override
  Future<void> saveMode(ThemeMode mode) async => this.mode = mode;
}

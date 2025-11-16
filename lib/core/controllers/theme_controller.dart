import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs);

  final SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.system;
  Color _primaryColor = AppTheme.primaryDefault;
  bool _reduceAnimations = false;
  bool _compactMode = false;

  ThemeMode get themeMode => _themeMode;
  Color get primaryColor => _primaryColor;
  bool get reduceAnimations => _reduceAnimations;
  bool get compactMode => _compactMode;

  Future<void> load() async {
    final mode = _prefs.getString('theme_mode');
    final color = _prefs.getInt('primary_color');
    _themeMode = _themeModeFromString(mode);
    if (color != null) {
      _primaryColor = Color(color);
    }
    _reduceAnimations = _prefs.getBool('reduce_animations') ?? false;
    _compactMode = _prefs.getBool('compact_mode') ?? false;
    notifyListeners();
  }

  ThemeData get darkTheme => AppTheme.buildDarkTheme(_primaryColor, reduceAnimations: _reduceAnimations);
  ThemeData get lightTheme => AppTheme.buildLightTheme(_primaryColor, reduceAnimations: _reduceAnimations);

  Future<void> updateThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme_mode', mode.name);
    notifyListeners();
  }

  Future<void> updatePrimaryColor(Color color) async {
    _primaryColor = color;
    await _prefs.setInt('primary_color', color.value);
    notifyListeners();
  }

  Future<void> updateReduceAnimations(bool value) async {
    _reduceAnimations = value;
    await _prefs.setBool('reduce_animations', value);
    notifyListeners();
  }

  Future<void> updateCompactMode(bool value) async {
    _compactMode = value;
    await _prefs.setBool('compact_mode', value);
    notifyListeners();
  }

  ThemeMode _themeModeFromString(String? mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

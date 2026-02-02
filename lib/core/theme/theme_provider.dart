import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:finpulse/data/local/hive_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> _loadTheme() async {
    try {
      final savedTheme = HiveService.getThemeMode();
      _themeMode = savedTheme;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to load theme: $e');
      }
    }
  }

  Future<void> toggleTheme() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      await HiveService.setThemeMode(_themeMode);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to save theme: $e');
      }
    }
  }
}
import 'package:flutter/material.dart';
import 'package:finpulse/data/local/hive_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final isDark = HiveService.getPrefsBox().get('is_dark_mode', defaultValue: false);
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load theme: $e');
    }
  }

  Future<void> toggleTheme() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    try {
      await HiveService.getPrefsBox().put('is_dark_mode', isDark);
    } catch (e) {
      debugPrint('Failed to save theme: $e');
    }
    notifyListeners();
  }
}
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/models/budget.dart';

class HiveService {
  static const String transactionsBox = 'transactions';
  static const String budgetsBox = 'budgets';
  static const String prefsBox = 'prefs';

  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox<Transaction>(transactionsBox);
    await Hive.openBox<Budget>(budgetsBox);
    await Hive.openBox(prefsBox);
  }

  static Box<Transaction> getTransactionsBox() =>
      Hive.box<Transaction>(transactionsBox);

  static Box<Budget> getBudgetsBox() =>
      Hive.box<Budget>(budgetsBox);

  static Box getPrefsBox() => Hive.box(prefsBox);

  static bool hasCompletedOnboarding() =>
      getPrefsBox().get('has_seen_onboarding', defaultValue: false);

  static Future<void> setOnboardingCompleted(bool value) =>
      getPrefsBox().put('has_seen_onboarding', value);

  static bool getSwipeHintShown() =>
      getPrefsBox().get('swipe_hint_shown', defaultValue: false);

  static Future<void> setSwipeHintShown(bool value) =>
      getPrefsBox().put('swipe_hint_shown', value);

  static ThemeMode getThemeMode() {
    final themeString = getPrefsBox().get('theme_mode', defaultValue: 'light');
    return themeString == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setThemeMode(ThemeMode mode) =>
      getPrefsBox().put('theme_mode', mode == ThemeMode.dark ? 'dark' : 'light');
}
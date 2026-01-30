// lib/data/local/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/models/budget.dart';

class HiveService {
  static const String transactionsBox = 'transactions';
  static const String budgetsBox = 'budgets';
  static const String prefsBox = 'prefs';

  static Future<void> init() async {
    await Hive.openBox<Transaction>(transactionsBox);
    await Hive.openBox<Budget>(budgetsBox);
    await Hive.openBox(prefsBox);
  }

  static Box<Transaction> getTransactionsBox() {
    return Hive.box<Transaction>(transactionsBox);
  }

  static Box<Budget> getBudgetsBox() {
    return Hive.box<Budget>(budgetsBox);
  }

  static bool hasCompletedOnboarding() {
    return getPrefsBox().get('has_seen_onboarding', defaultValue: false);
  }

  static Future<void> setOnboardingCompleted(bool value) async {
    await getPrefsBox().put('has_seen_onboarding', value);
  }

  static Box getPrefsBox() {
    return Hive.box(prefsBox);
  }

  static bool getSwipeHintShown() {
    return getPrefsBox().get('swipe_hint_shown', defaultValue: false);
  }

  static Future<void> setSwipeHintShown(bool value) async {
    await getPrefsBox().put('swipe_hint_shown', value);
  }
}
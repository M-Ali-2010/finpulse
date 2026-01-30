// lib/providers/budget_provider.dart
import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/budget.dart';
import 'package:finpulse/data/repositories/budget_repository.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetRepository _repository;
  List<Budget> _budgets = [];
  bool _isLoading = false;

  BudgetProvider(this._repository) {
    loadBudgets();
  }

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;

  List<Budget> get currentMonthBudgets {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return _budgets.where((b) =>
    b.month.year == currentMonth.year &&
        b.month.month == currentMonth.month
    ).toList();
  }

  Budget? getBudgetForCategory(String categoryId) {
    try {
      return currentMonthBudgets.firstWhere((b) => b.categoryId == categoryId);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadBudgets() async {
    _isLoading = true;
    notifyListeners();

    _budgets = await _repository.getAllBudgets();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addBudget(Budget budget) async {
    await _repository.addBudget(budget);
    await loadBudgets();
  }

  Future<void> updateBudget(Budget budget) async {
    await _repository.updateBudget(budget);
    await loadBudgets();
  }

  Future<void> deleteBudget(String id) async {
    await _repository.deleteBudget(id);
    await loadBudgets();
  }
}
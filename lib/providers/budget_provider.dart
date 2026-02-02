import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/budget.dart';
import 'package:finpulse/data/repositories/budget_repository.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetRepository _repository;
  List<Budget> _budgets = [];
  bool _isLoading = false;
  String? _errorMessage;

  BudgetProvider(this._repository) {
    loadBudgets();
  }

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _budgets = await _repository.getAllBudgets();
    } catch (e) {
      _errorMessage = 'Failed to load budgets';
      if (kDebugMode) {
        debugPrint('Load budgets error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBudget(Budget budget) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _repository.addBudget(budget);
      await loadBudgets();
    } catch (e) {
      _errorMessage = 'Failed to add budget';
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('Add budget error: $e');
      }
      rethrow;
    }
  }

  Future<void> updateBudget(Budget budget) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _repository.updateBudget(budget);
      await loadBudgets();
    } catch (e) {
      _errorMessage = 'Failed to update budget';
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('Update budget error: $e');
      }
      rethrow;
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _repository.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      _errorMessage = 'Failed to delete budget';
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('Delete budget error: $e');
      }
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/domain/services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service;

  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Cache fields
  double? _cachedTotalBalance;
  double? _cachedTotalIncome;
  double? _cachedTotalExpense;
  Map<String, double>? _cachedCategorySpending;
  Map<String, double>? _cachedMonthlyCategorySpending;
  double? _cachedMonthlyIncome;
  double? _cachedMonthlyExpenses;
  double? _cachedMonthlyBalance;

  TransactionProvider(this._service) {
    loadTransactions();
  }

  // ─── Getters ────────────────────────────────────────────────────────────────

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // All-time totals (cached)
  double get totalBalance {
    _cachedTotalBalance ??= totalIncome - totalExpense;
    return _cachedTotalBalance!;
  }

  double get totalIncome {
    _cachedTotalIncome ??= _transactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    return _cachedTotalIncome!;
  }

  double get totalExpense {
    _cachedTotalExpense ??= _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    return _cachedTotalExpense!;
  }

  // Recent transactions (last 10)
  List<Transaction> get recentTransactions {
    final sorted = List<Transaction>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(10).toList();
  }

  // All-time category spending (cached)
  Map<String, double> get categorySpending {
    if (_cachedCategorySpending != null) {
      return Map.unmodifiable(_cachedCategorySpending!);
    }

    final Map<String, double> spending = {};
    for (var t in _transactions) {
      if (t.type == TransactionType.expense) {
        spending.update(
          t.category,
              (value) => value + t.amount,
          ifAbsent: () => t.amount,
        );
      }
    }

    _cachedCategorySpending = Map.unmodifiable(spending);
    return _cachedCategorySpending!;
  }

  // ─── Monthly Getters ────────────────────────────────────────────────────────

  DateTime get _startOfCurrentMonth {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  List<Transaction> get monthlyTransactions {
    final start = _startOfCurrentMonth;
    return _transactions.where((t) => !t.date.isBefore(start)).toList();
  }

  double get monthlyIncome {
    _cachedMonthlyIncome ??= monthlyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    return _cachedMonthlyIncome!;
  }

  double get monthlyExpenses {
    _cachedMonthlyExpenses ??= monthlyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    return _cachedMonthlyExpenses!;
  }

  double get monthlyBalance {
    _cachedMonthlyBalance ??= monthlyIncome - monthlyExpenses;
    return _cachedMonthlyBalance!;
  }

  Map<String, double> get monthlyCategorySpending {
    if (_cachedMonthlyCategorySpending != null) {
      return Map.unmodifiable(_cachedMonthlyCategorySpending!);
    }

    final Map<String, double> spending = {};
    final start = _startOfCurrentMonth;

    for (var t in _transactions) {
      if (t.type == TransactionType.expense && !t.date.isBefore(start)) {
        spending.update(
          t.category,
              (value) => value + t.amount,
          ifAbsent: () => t.amount,
        );
      }
    }

    _cachedMonthlyCategorySpending = Map.unmodifiable(spending);
    return _cachedMonthlyCategorySpending!;
  }

  // Daily expenses grouped by day (for trend charts)
  Map<DateTime, double> get dailyExpensesThisMonth {
    final map = <DateTime, double>{};
    final start = _startOfCurrentMonth;

    for (var t in monthlyTransactions) {
      if (t.type == TransactionType.expense) {
        final day = DateTime(t.date.year, t.date.month, t.date.day);
        map.update(day, (value) => value + t.amount, ifAbsent: () => t.amount);
      }
    }

    return map;
  }

  // ─── Cache Management ───────────────────────────────────────────────────────

  void _invalidateCache() {
    _cachedTotalBalance = null;
    _cachedTotalIncome = null;
    _cachedTotalExpense = null;
    _cachedCategorySpending = null;
    _cachedMonthlyIncome = null;
    _cachedMonthlyExpenses = null;
    _cachedMonthlyBalance = null;
    _cachedMonthlyCategorySpending = null;
  }

  // ─── CRUD Operations ────────────────────────────────────────────────────────

  Future<void> loadTransactions() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _transactions = await _service.getAllTransactions();
      _invalidateCache();
    } catch (e) {
      _errorMessage = 'Failed to load transactions: $e';
      if (kDebugMode) {
        debugPrint('Load transactions error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.addTransaction(transaction);
      await loadTransactions(); // reload to keep UI in sync
    } catch (e) {
      _errorMessage = 'Failed to add transaction';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.updateTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      _errorMessage = 'Failed to update transaction';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      _errorMessage = 'Failed to delete transaction';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
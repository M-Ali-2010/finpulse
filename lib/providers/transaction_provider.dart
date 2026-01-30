import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/domain/services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service;

  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Cache
  double? _cachedTotalBalance;
  double? _cachedTotalIncome;
  double? _cachedTotalExpense;
  Map<String, double>? _cachedCategorySpending;

  TransactionProvider(this._service) {
    loadTransactions();
  }

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalBalance {
    _cachedTotalBalance ??= (totalIncome - totalExpense);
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

  List<Transaction> get recentTransactions {
    final sorted = [..._transactions]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(10).toList();
  }

  Map<String, double> get categorySpending {
    if (_cachedCategorySpending != null) return _cachedCategorySpending!;

    final Map<String, double> spending = {};
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    for (var transaction in _transactions) {
      final isThisMonth = transaction.date.isAfter(startOfMonth) ||
          transaction.date.isAtSameMomentAs(startOfMonth);

      if (transaction.type == TransactionType.expense && isThisMonth) {
        spending.update(
          transaction.category,
              (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
    }

    _cachedCategorySpending = Map.unmodifiable(spending);
    return _cachedCategorySpending!;
  }

  List<Transaction> getTransactionsPage(int page, {int pageSize = 50}) {
    final start = page * pageSize;
    final end = start + pageSize;
    if (start >= _transactions.length) return [];
    return _transactions.sublist(
      start,
      end > _transactions.length ? _transactions.length : end,
    );
  }

  void _invalidateCache() {
    _cachedTotalBalance = null;
    _cachedTotalIncome = null;
    _cachedTotalExpense = null;
    _cachedCategorySpending = null;
  }

  Future<void> loadTransactions() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _transactions = await _service.getAllTransactions();
      _invalidateCache();
    } catch (e) {
      _errorMessage = 'Failed to load transactions';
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
      await loadTransactions();
    } catch (e) {
      _errorMessage = 'Failed to add transaction';
      _isLoading = false;
      notifyListeners();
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
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
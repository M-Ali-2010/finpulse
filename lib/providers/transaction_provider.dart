import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  
  TransactionProvider(this._repository) {
    loadTransactions();
  }
  
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  
  double get totalBalance {
    double income = _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    double expense = _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    return income - expense;
  }
  
  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }
  
  double get totalExpense {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }
  
  List<Transaction> get recentTransactions {
    return _transactions.take(10).toList();
  }
  
  Map<String, double> get categorySpending {
    final Map<String, double> spending = {};
    for (var transaction in _transactions) {
      if (transaction.type == TransactionType.expense) {
        spending.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
    }
    return spending;
  }
  
  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    
    _transactions = await _repository.getAllTransactions();
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> addTransaction(Transaction transaction) async {
    await _repository.addTransaction(transaction);
    await loadTransactions();
  }
  
  Future<void> updateTransaction(Transaction transaction) async {
    await _repository.updateTransaction(transaction);
    await loadTransactions();
  }
  
  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    await loadTransactions();
  }
}

// lib/domain/services/transaction_service.dart
import 'package:flutter/foundation.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/repositories/transaction_repository.dart';

class TransactionService {
  final TransactionRepository _repository;

  TransactionService(this._repository);

  Future<void> addTransaction(Transaction transaction) async {
    try {
      _validateTransaction(transaction);
      await _repository.addTransaction(transaction);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Add transaction error: $e');
      }
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    _validateTransaction(transaction);
    await _repository.updateTransaction(transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
  }

  Future<List<Transaction>> getAllTransactions() async {
    return await _repository.getAllTransactions();
  }

  void _validateTransaction(Transaction transaction) {
    if (transaction.amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    if (transaction.amount > 1000000) {
      throw ArgumentError('Amount exceeds maximum limit');
    }
    if (transaction.category.isEmpty) {
      throw ArgumentError('Category is required');
    }
  }
}
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/local/hive_service.dart';

class TransactionRepository {
  Future<List<Transaction>> getAllTransactions() async {
    final box = HiveService.getTransactionsBox();
    return box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(Transaction transaction) async {
    final box = HiveService.getTransactionsBox();
    await box.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final box = HiveService.getTransactionsBox();
    await box.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    final box = HiveService.getTransactionsBox();
    await box.delete(id);
  }

  Future<Transaction?> getTransaction(String id) async {
    final box = HiveService.getTransactionsBox();
    return box.get(id);
  }
}

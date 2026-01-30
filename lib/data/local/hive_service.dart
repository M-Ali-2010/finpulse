import 'package:hive_flutter/hive_flutter.dart';
import 'package:finpulse/data/models/transaction.dart';

class HiveService {
  static const String transactionsBox = 'transactions';
  
  static Future<void> init() async {
    await Hive.openBox<Transaction>(transactionsBox);
  }
  
  static Box<Transaction> getTransactionsBox() {
    return Hive.box<Transaction>(transactionsBox);
  }
}

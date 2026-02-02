import 'package:finpulse/data/models/budget.dart';
import 'package:finpulse/data/local/hive_service.dart';

class BudgetRepository {
  Future<List<Budget>> getAllBudgets() async {
    final box = HiveService.getBudgetsBox();
    return box.values.toList();
  }

  Future<void> addBudget(Budget budget) async {
    final box = HiveService.getBudgetsBox();
    await box.put(budget.id, budget);
  }

  Future<void> updateBudget(Budget budget) async {
    final box = HiveService.getBudgetsBox();
    await box.put(budget.id, budget);
  }

  Future<void> replaceAllBudgets(List<Budget> budgets) async {
    final box = HiveService.getBudgetsBox();
    await box.clear();
    for (final b in budgets) {
      await box.put(b.id, b);
    }
  }

  Future<void> deleteBudget(String id) async {
    final box = HiveService.getBudgetsBox();
    await box.delete(id);
  }

  Future<Budget?> getBudget(String id) async {
    final box = HiveService.getBudgetsBox();
    return box.get(id);
  }
}
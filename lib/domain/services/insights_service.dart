import 'package:finpulse/data/models/insight.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

class InsightsService {
  List<Insight> generateInsights(
      List<Transaction> transactions,
      Map<String, double> budgets,
      ) {
    final insights = <Insight>[];
    final now = DateTime.now();

    final categorySpending = _calculateCategorySpending(transactions);

    for (final entry in budgets.entries) {
      final spent = categorySpending[entry.key] ?? 0;
      final limit = entry.value;
      final percentage = (spent / limit) * 100;

      if (percentage >= 100) {
        insights.add(Insight(
          id: const Uuid().v4(),
          title: 'Budget Exceeded',
          message:
          'You\'ve exceeded your ${AppConstants.getCategoryById(entry.key).name} budget by \$${(spent - limit).toStringAsFixed(0)}',
          type: InsightType.warning,
          categoryId: entry.key,
          createdAt: now,
        ));
      } else if (percentage >= 80) {
        insights.add(Insight(
          id: const Uuid().v4(),
          title: 'Budget Alert',
          message:
          'You\'ve used ${percentage.toStringAsFixed(0)}% of your ${AppConstants.getCategoryById(entry.key).name} budget',
          type: InsightType.warning,
          categoryId: entry.key,
          createdAt: now,
        ));
      }
    }

    final thisMonth = _getThisMonthTransactions(transactions);
    final lastMonth = _getLastMonthTransactions(transactions);

    final income = thisMonth
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expense = thisMonth
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final savings = income - expense;

    if (savings > 0) {
      insights.add(Insight(
        id: const Uuid().v4(),
        title: 'Great Job!',
        message: 'You saved \$${savings.toStringAsFixed(0)} this month',
        type: InsightType.success,
        createdAt: now,
      ));
    }

    final thisMonthExpense = expense;
    final lastMonthExpense = lastMonth
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    if (lastMonthExpense > 0) {
      final change = ((thisMonthExpense - lastMonthExpense) / lastMonthExpense) * 100;
      if (change > 20) {
        insights.add(Insight(
          id: const Uuid().v4(),
          title: 'Spending Alert',
          message: 'Your spending is up ${change.toStringAsFixed(0)}% vs last month',
          type: InsightType.warning,
          createdAt: now,
        ));
      }
    }

    return insights;
  }

  Map<String, double> _calculateCategorySpending(List<Transaction> transactions) {
    final spending = <String, double>{};
    final thisMonth = _getThisMonthTransactions(transactions);

    for (var tx in thisMonth) {
      if (tx.type == TransactionType.expense) {
        spending.update(
          tx.category,
              (value) => value + tx.amount,
          ifAbsent: () => tx.amount,
        );
      }
    }
    return spending;
  }

  List<Transaction> _getThisMonthTransactions(List<Transaction> transactions) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return transactions
        .where((t) =>
    t.date.isAfter(startOfMonth) || t.date.isAtSameMomentAs(startOfMonth))
        .toList();
  }

  List<Transaction> _getLastMonthTransactions(List<Transaction> transactions) {
    final now = DateTime.now();

    DateTime getLastMonthStart(DateTime now) {
      if (now.month == 1) return DateTime(now.year - 1, 12, 1);
      return DateTime(now.year, now.month - 1, 1);
    }

    final lastMonthStart = getLastMonthStart(now);
    final endOfLastMonth = DateTime(now.year, now.month, 0, 23, 59, 59);

    return transactions.where((t) {
      return (t.date.isAfter(lastMonthStart) ||
          t.date.isAtSameMomentAs(lastMonthStart)) &&
          (t.date.isBefore(endOfLastMonth) ||
              t.date.isAtSameMomentAs(endOfLastMonth));
    }).toList();
  }
}
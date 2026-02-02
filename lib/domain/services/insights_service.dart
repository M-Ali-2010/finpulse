import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/models/insight.dart';

class InsightsService {
  List<Insight> generateInsights(
      List<Transaction> transactions,
      Map<String, double> budgetLimits,
      ) {
    final insights = <Insight>[];
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final thisMonthTxs = transactions.where((t) =>
    t.date.isAfter(startOfMonth) || t.date.isAtSameMomentAs(startOfMonth));

    final categorySpending = <String, double>{};
    for (final tx in thisMonthTxs) {
      if (tx.type == TransactionType.expense) {
        categorySpending.update(
          tx.category,
              (value) => value + tx.amount,
          ifAbsent: () => tx.amount,
        );
      }
    }

    for (final entry in categorySpending.entries) {
      final categoryId = entry.key;
      final spent = entry.value;
      final limit = budgetLimits[categoryId];

      if (limit != null) {
        final percentage = (spent / limit * 100);

        if (percentage >= 90) {
          insights.add(Insight(
            id: 'warning_$categoryId',
            title: 'Budget Alert',
            message: 'You\'ve used ${percentage.toStringAsFixed(0)}% of your budget',
            type: InsightType.warning,
            categoryId: categoryId,
            createdAt: DateTime.now(),
          ));
        }
      }
    }

    final totalIncome = thisMonthTxs
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (sum, t) => sum + t.amount);

    final totalExpense = thisMonthTxs
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (sum, t) => sum + t.amount);

    if (totalIncome > 0) {
      final savingsRate = ((totalIncome - totalExpense) / totalIncome * 100);
      if (savingsRate >= 20) {
        insights.add(Insight(
          id: 'success_savings',
          title: 'Great Savings!',
          message: 'You\'re saving ${savingsRate.toStringAsFixed(0)}% this month',
          type: InsightType.success,
          createdAt: DateTime.now(),
        ));
      }
    }

    if (insights.isEmpty && transactions.isNotEmpty) {
      insights.add(Insight(
        id: 'info_tracking',
        title: 'Good Job!',
        message: 'Keep tracking your expenses to build better habits',
        type: InsightType.info,
        createdAt: DateTime.now(),
      ));
    }

    return insights;
  }
}
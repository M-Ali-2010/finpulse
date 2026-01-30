// lib/presentation/screens/dashboard/widgets/budget_progress_card.dart
import 'package:flutter/material.dart';
import 'package:finpulse/core/theme/app_theme.dart';
import 'package:finpulse/core/constants/app_constants.dart';
import 'package:finpulse/core/utils/format_utils.dart';

class BudgetProgressCard extends StatelessWidget {
  final String categoryId;
  final double spent;
  final double limit;

  const BudgetProgressCard({
    super.key,
    required this.categoryId,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final category = AppConstants.getCategoryById(categoryId);
    final percentage = (spent / limit).clamp(0.0, 1.0);
    final isWarning = percentage >= 0.8;
    final isExceeded = percentage >= 1.0;
    final remaining = (limit - spent).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExceeded
              ? AppTheme.errorRed.withOpacity(0.3)
              : isWarning
              ? Colors.orange.withOpacity(0.3)
              : Colors.transparent,
          width: isExceeded || isWarning ? 2 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(category.color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(category.icon, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isExceeded
                          ? 'Exceeded by ${FormatUtils.formatCurrency(spent - limit)}'
                          : '${FormatUtils.formatCurrency(remaining)} remaining',
                      style: TextStyle(
                        fontSize: 11,
                        color: isExceeded
                            ? AppTheme.errorRed
                            : Theme.of(context).textTheme.bodyMedium!.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(percentage * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isExceeded
                      ? AppTheme.errorRed
                      : isWarning
                      ? Colors.orange
                      : Color(category.color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isExceeded
                            ? [AppTheme.errorRed, AppTheme.errorRed.withOpacity(0.7)]
                            : isWarning
                            ? [Colors.orange, Colors.orange.withOpacity(0.7)]
                            : [Color(category.color), Color(category.color).withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                FormatUtils.formatCurrency(spent),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
              Text(
                FormatUtils.formatCurrency(limit),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
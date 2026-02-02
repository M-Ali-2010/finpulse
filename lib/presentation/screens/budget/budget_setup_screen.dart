import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:finpulse/providers/budget_provider.dart';
import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/data/models/budget.dart';
import 'package:finpulse/core/theme/app_theme.dart';
import 'package:finpulse/core/constants/app_constants.dart';
import 'package:finpulse/core/utils/format_utils.dart';
import 'package:finpulse/presentation/screens/dashboard/widgets/finpulse_loader.dart';

class BudgetSetupScreen extends StatefulWidget {
  const BudgetSetupScreen({super.key});

  @override
  State<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends State<BudgetSetupScreen> {
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    for (var category in AppConstants.expenseCategories) {
      _controllers[category.id] = TextEditingController();
    }
    _loadExistingBudgets();
  }

  void _loadExistingBudgets() {
    final budgetProvider = context.read<BudgetProvider>();
    final existingBudgets = budgetProvider.currentMonthBudgets;

    for (var budget in existingBudgets) {
      final controller = _controllers[budget.categoryId];
      if (controller != null) {
        controller.text = budget.limit.toStringAsFixed(0);
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.lightImpact();
    try {
      await context.read<BudgetProvider>().loadBudgets();
      await context.read<TransactionProvider>().loadTransactions();
      HapticFeedback.lightImpact();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to refresh data'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  Future<void> _saveBudgets() async {
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    final budgetProvider = context.read<BudgetProvider>();
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    try {
      for (var category in AppConstants.expenseCategories) {
        final controller = _controllers[category.id];
        final text = controller?.text ?? '';

        if (text.isNotEmpty) {
          final limit = double.tryParse(text);
          if (limit != null && limit > 0) {
            final existingBudget = budgetProvider.getBudgetForCategory(category.id);

            if (existingBudget != null) {
              await budgetProvider.updateBudget(
                existingBudget.copyWith(limit: limit),
              );
            } else {
              final budget = Budget(
                id: const Uuid().v4(),
                categoryId: category.id,
                limit: limit,
                month: currentMonth,
              );
              await budgetProvider.addBudget(budget);
            }
          }
        }
      }

      if (!mounted) return;

      context.pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Budgets saved successfully!',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.primaryGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(20),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Failed to save budgets',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.errorRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(20),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteBudget(String categoryId) async {
    HapticFeedback.mediumImpact();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.delete_outline, color: AppTheme.errorRed),
            const SizedBox(width: 12),
            Text(
              'Delete Budget',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge!.color,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'Remove budget limit for this category?',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium!.color,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final budgetProvider = context.read<BudgetProvider>();
      final budget = budgetProvider.getBudgetForCategory(categoryId);

      if (budget != null) {
        try {
          await budgetProvider.deleteBudget(budget.id);
          _controllers[categoryId]?.clear();

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Budget deleted'),
              backgroundColor: AppTheme.primaryGreen,
            ),
          );
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete budget'),
              backgroundColor: AppTheme.errorRed,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () {
              context.go('/analytics');
            },
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
          ),
        ),
        title: Text(
          'Manage Budgets',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _handleRefresh,
              color: AppTheme.primaryGreen,
              child: Consumer2<TransactionProvider, BudgetProvider>(
                builder: (context, txProvider, budgetProvider, _) {
                  if (txProvider.errorMessage != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(txProvider.errorMessage!)),
                      );
                      txProvider.clearError();
                    });
                  }
                  if (budgetProvider.errorMessage != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(budgetProvider.errorMessage!)),
                      );
                      budgetProvider.clearError();
                    });
                  }
                  final categorySpending = txProvider.categorySpending;

                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'Set Monthly Limits',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Control your spending by setting budgets for each category',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...AppConstants.expenseCategories.map((category) {
                        final spent = categorySpending[category.id] ?? 0.0;
                        return _buildBudgetField(
                          context,
                          category,
                          spent,
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveBudgets,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: _isSaving
                      ? const FinPulseLoader(
                    size: 20,
                    color: Colors.white,
                  )
                      : const Text(
                    'Save Budgets',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetField(
      BuildContext context,
      CategoryData category,
      double currentSpent,
      ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValue = _controllers[category.id]!.text.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(category.color).withOpacity(0.15),
                      Color(category.color).withOpacity(0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    category.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Spent: ${FormatUtils.formatCurrency(currentSpent)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasValue)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: AppTheme.errorRed,
                  ),
                  onPressed: () => _deleteBudget(category.id),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : const Color(0xFFE5E7EB),
                width: 1,
              ),
            ),
            child: TextField(
              controller: _controllers[category.id],
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge!.color,
              ),
              onChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Set monthly limit',
                hintStyle: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium!.color?.withOpacity(0.5),
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Text(
                    '\$',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
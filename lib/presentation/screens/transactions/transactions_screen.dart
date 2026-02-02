import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/core/theme/app_theme.dart';
import 'package:finpulse/core/utils/format_utils.dart';
import 'package:finpulse/core/constants/app_constants.dart';
import 'package:finpulse/core/constants/app_strings.dart';
import 'package:finpulse/presentation/screens/dashboard/widgets/finpulse_loader.dart';
import 'package:finpulse/presentation/screens/dashboard/widgets/add_transaction_sheet.dart';
import 'package:finpulse/data/local/hive_service.dart';

enum TxFilter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TxFilter _filter = TxFilter.all;
  String _search = '';
  bool _showSwipeHint = false;

  @override
  void initState() {
    super.initState();
    _checkSwipeHint();
  }

  Future<void> _checkSwipeHint() async {
    final shown = HiveService.getSwipeHintShown();
    if (!shown && mounted) {
      setState(() => _showSwipeHint = true);

      await Future.delayed(const Duration(seconds: 3));

      if (!mounted) return;
      setState(() => _showSwipeHint = false);

      if (!mounted) return;
      await HiveService.setSwipeHintShown(true);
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
              context.go('/');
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
          AppStrings.transactions,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).textTheme.bodyLarge!.color,
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, provider, _) {
                if (provider.errorMessage != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(provider.errorMessage!)),
                    );
                    provider.clearError();
                  });
                }

                if (provider.isLoading) {
                  return const Center(
                    child: FinPulseLoader(size: 32),
                  );
                }

                var txs = provider.transactions;
                if (_filter == TxFilter.income) {
                  txs = txs.where((t) => t.type == TransactionType.income).toList();
                } else if (_filter == TxFilter.expense) {
                  txs = txs.where((t) => t.type == TransactionType.expense).toList();
                }

                if (_search.isNotEmpty) {
                  txs = txs.where((t) =>
                  (t.note ?? '').toLowerCase().contains(_search.toLowerCase()) ||
                      AppConstants.getCategoryById(t.category)
                          .name
                          .toLowerCase()
                          .contains(_search.toLowerCase()))
                      .toList();
                }

                if (txs.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: txs.length,
                  itemBuilder: (context, i) =>
                      _buildTransactionItem(context, txs[i], provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
            decoration: InputDecoration(
              hintText: AppStrings.searchTransactions,
              hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
              prefixIcon: Icon(Icons.search, color: Theme.of(context).iconTheme.color),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: TxFilter.values.map((f) {
              final selected = _filter == f;
              final label = f == TxFilter.all
                  ? AppStrings.all
                  : f == TxFilter.income
                  ? AppStrings.income
                  : AppStrings.expenses;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryGreen : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(label,
                          style: TextStyle(
                              color: selected ? Colors.white : Theme.of(context).textTheme.bodyLarge!.color,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
      BuildContext context, Transaction t, TransactionProvider provider) {
    final category = AppConstants.getCategoryById(t.category);
    final isExpense = t.type == TransactionType.expense;

    return Stack(
      children: [
        Dismissible(
          key: ValueKey(t.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.errorRed,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) async => true,
          onDismissed: (_) async {
            final deleted = t;
            try {
              await provider.deleteTransaction(t.id);
              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.transactionDeleted),
                  action: SnackBarAction(
                    label: 'UNDO',
                    onPressed: () => provider.addTransaction(deleted),
                  ),
                ),
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Failed to delete transaction'),
                  backgroundColor: AppTheme.errorRed,
                ),
              );
            }
          },
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddTransactionSheet(transaction: t),
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Theme.of(context).shadowColor.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(category.color).withOpacity(0.15),
                    child: Text(category.icon, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.note ?? category.name,
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Theme.of(context).textTheme.bodyLarge!.color)),
                        const SizedBox(height: 4),
                        Text(category.name,
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).textTheme.bodyMedium!.color)),
                      ],
                    ),
                  ),
                  Text(
                    '${isExpense ? '-' : '+'}${FormatUtils.formatCurrency(t.amount)}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isExpense ? AppTheme.errorRed : AppTheme.incomeGreen),
                  )
                ],
              ),
            ),
          ),
        ),
        if (_showSwipeHint)
          Positioned(
            right: 16,
            top: 0,
            bottom: 12,
            child: Center(
              child: AnimatedOpacity(
                opacity: _showSwipeHint ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Row(
                  children: [
                    Icon(Icons.swipe_left, color: Colors.grey.shade600, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      'Swipe to delete',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() => Center(
    child: Text(
      AppStrings.noTransactionsFound,
      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
    ),
  );
}
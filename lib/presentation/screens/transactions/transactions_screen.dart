import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/core/theme/app_theme.dart';
import 'package:finpulse/core/utils/format_utils.dart';
import 'package:finpulse/core/constants/app_constants.dart';
import 'package:finpulse/presentation/screens/dashboard/widgets/add_transaction_sheet.dart';
import 'package:finpulse/presentation/screens/dashboard/dashboard_screen.dart';

enum TxFilter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TxFilter _filter = TxFilter.all;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                    (route) => false,
              );
            },
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Colors.black,
              ),
            ),
          ),
        ),
        title: const Text('Transactions'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ), // ← ВОТ ЭТОЙ СКОБКИ НЕ ХВАТАЛО

      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, provider, _) {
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
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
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
                  ? 'All'
                  : f == TxFilter.income
                  ? 'Income'
                  : 'Expense';
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryGreen : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(label,
                          style: TextStyle(
                              color: selected ? Colors.white : Colors.black,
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

    return Dismissible(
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
        await provider.deleteTransaction(t.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Deleted'),
            action: SnackBarAction(
              label: 'UNDO',
              onPressed: () => provider.addTransaction(deleted),
            ),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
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
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(category.name,
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Text(
              '${isExpense ? '-' : '+'}${FormatUtils.formatCurrency(t.amount)}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color:
                  isExpense ? AppTheme.errorRed : AppTheme.incomeGreen),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() => const Center(
    child: Text('No transactions found'),
  );
}
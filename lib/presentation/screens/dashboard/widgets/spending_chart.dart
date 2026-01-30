import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ HAPTIC
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/core/theme/app_theme.dart';
import 'package:finpulse/core/constants/app_constants.dart';

class SpendingChart extends StatefulWidget {
  const SpendingChart({super.key});

  @override
  State<SpendingChart> createState() => _SpendingChartState();
}

class _SpendingChartState extends State<SpendingChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categorySpending =
    context.select<TransactionProvider, Map<String, double>>(
          (provider) => provider.categorySpending,
    );

    if (categorySpending.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryGreen.withOpacity(0.15),
                    AppTheme.primaryGreen.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.pie_chart_outline_rounded,
                size: 40,
                color: AppTheme.primaryGreen.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No spending data yet',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium!.color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final sortedEntries = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategories = sortedEntries.take(5).toList();
    final total = topCategories.fold<double>(0, (sum, e) => sum + e.value);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          children: [
            Expanded(
              flex: 3,
              child: AspectRatio(
                aspectRatio: 1,
                child: PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchedIndex = -1;
                            return;
                          }
                          _touchedIndex = pieTouchResponse
                              .touchedSection!.touchedSectionIndex;

                          // 🔥 HAPTIC FEEDBACK
                          HapticFeedback.selectionClick();
                        });
                      },
                    ),
                    sectionsSpace: 3,
                    centerSpaceRadius: 50,
                    sections: _buildSections(topCategories, total),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: topCategories.asMap().entries.map((entry) {
                  final index = entry.key;
                  final categoryEntry = entry.value;
                  final category =
                  AppConstants.getCategoryById(categoryEntry.key);
                  final percentage = (categoryEntry.value / total * 100);
                  final isTouched = index == _touchedIndex;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isTouched ? 14 : 10,
                          height: isTouched ? 14 : 10,
                          decoration: BoxDecoration(
                            color: Color(category.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            category.name,
                            style: TextStyle(
                              fontSize: isTouched ? 13 : 12,
                              fontWeight:
                              isTouched ? FontWeight.w700 : FontWeight.w600,
                              color:
                              Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .color
                                ?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  List<PieChartSectionData> _buildSections(
      List<MapEntry<String, double>> topCategories, double total) {
    return topCategories.asMap().entries.map((entry) {
      final index = entry.key;
      final categoryEntry = entry.value;
      final category = AppConstants.getCategoryById(categoryEntry.key);
      final percentage = (categoryEntry.value / total * 100);
      final isTouched = index == _touchedIndex;
      final radius = isTouched ? 48.0 : 42.0;

      return PieChartSectionData(
        value: categoryEntry.value * _animation.value,
        title: isTouched ? '${percentage.toStringAsFixed(1)}%' : '',
        color: Color(category.color),
        radius: radius,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }).toList();
  }
}
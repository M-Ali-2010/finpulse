import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finpulse/data/models/insight.dart';
import 'package:finpulse/core/theme/app_theme.dart';

class InsightsSection extends StatelessWidget {
  final List<Insight> insights;
  final Function(Insight)? onInsightTap;

  const InsightsSection({
    super.key,
    required this.insights,
    this.onInsightTap,
  });

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Smart Insights',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge!.color,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...insights.take(3).map((insight) => Padding(
          padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
          child: _buildInsightCard(context, insight),
        )),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context, Insight insight) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color color;
    IconData icon;

    switch (insight.type) {
      case InsightType.warning:
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
        break;
      case InsightType.success:
        color = AppTheme.incomeGreen;
        icon = Icons.check_circle_outline;
        break;
      case InsightType.info:
        color = Colors.blue;
        icon = Icons.info_outline;
        break;
    }

    return GestureDetector(
      onTap: () {
        if (onInsightTap != null) {
          HapticFeedback.lightImpact();
          onInsightTap!(insight);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    insight.message,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (onInsightTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: color.withOpacity(0.5),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/finance_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/companion_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/spend_bar_chart.dart';
import '../widgets/summary_metric_card.dart';
import '../widgets/transaction_list_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onAddTransaction,
    required this.onOpenTransactions,
    required this.onOpenInsights,
  });

  final Future<void> Function() onAddTransaction;
  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenInsights;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceStore>();
    final snapshot = store.snapshot;
    final recentTransactions = store.recentTransactions;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Money habits',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'A calm daily snapshot of what is coming in, what is going out, and how your goals are moving.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          CompanionCard(
            backgroundColor: AppThemeColors.pine,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current balance',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white.withOpacity(0.86),
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppFormatters.currency(snapshot.balance),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  snapshot.isSavingsGoalReached
                      ? 'Your savings target is already covered for this month.'
                      : 'You are ${AppFormatters.currency((snapshot.monthlySavingsTarget - snapshot.monthlySavings).clamp(0, double.infinity))} away from this month\'s goal.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _DashboardBadge(
                      icon: Icons.savings_rounded,
                      label:
                          'Saved ${AppFormatters.currency(snapshot.monthlySavings)} this month',
                    ),
                    _DashboardBadge(
                      icon: Icons.local_fire_department_rounded,
                      label:
                          '${snapshot.currentNoSpendStreak} day no-spend streak',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;
              final cardWidth = compact
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: SummaryMetricCard(
                      label: 'Total income',
                      value: AppFormatters.currency(snapshot.totalIncome),
                      icon: Icons.arrow_downward_rounded,
                      accent: AppThemeColors.mint,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: SummaryMetricCard(
                      label: 'Total expenses',
                      value: AppFormatters.currency(snapshot.totalExpenses),
                      icon: Icons.arrow_upward_rounded,
                      accent: AppThemeColors.rose,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: SummaryMetricCard(
                      label: 'Monthly savings',
                      value: AppFormatters.currency(snapshot.monthlySavings),
                      icon: Icons.savings_rounded,
                      accent: AppThemeColors.coral,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: SummaryMetricCard(
                      label: 'Goal progress',
                      value: AppFormatters.percentage(
                        snapshot.monthlySavingsProgress,
                      ),
                      icon: Icons.flag_rounded,
                      accent: AppThemeColors.pine,
                      subtitle:
                          '${snapshot.currentNoSpendStreak}/${snapshot.noSpendStreakTarget} streak days',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                  title: 'Weekly trend',
                  actionLabel: 'See insights',
                  onAction: onOpenInsights,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your last seven days of spending, with peaks easy to spot at a glance.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                SpendBarChart(
                  points: snapshot.weeklyTrend
                      .map(
                        (point) => BarChartPoint(
                          label: point.label,
                          value: point.amount,
                          color: AppThemeColors.coral,
                        ),
                      )
                      .toList(),
                  showValueLabels: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeader(title: 'Category mix'),
                const SizedBox(height: 8),
                if (snapshot.categoryBreakdown.isEmpty)
                  const EmptyStateView(
                    icon: Icons.pie_chart_outline_rounded,
                    title: 'No category data yet',
                    subtitle:
                        'Add a couple of expenses and the companion will start showing how your spending is split.',
                  )
                else
                  CategoryBreakdown(categories: snapshot.categoryBreakdown),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                  title: 'Recent activity',
                  actionLabel: 'View all',
                  onAction: onOpenTransactions,
                ),
                const SizedBox(height: 8),
                if (recentTransactions.isEmpty)
                  EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Start with your first entry',
                    subtitle:
                        'Logging one or two transactions is enough to make the dashboard come alive.',
                    actionLabel: 'Add transaction',
                    onAction: () {
                      onAddTransaction();
                    },
                  )
                else
                  Column(
                    children: List.generate(recentTransactions.length, (index) {
                      final transaction = recentTransactions[index];
                      final isLast = index == recentTransactions.length - 1;
                      return Column(
                        children: [
                          TransactionListTile(transaction: transaction),
                          if (!isLast) const Divider(height: 1),
                        ],
                      );
                    }),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _DashboardBadge extends StatelessWidget {
  const _DashboardBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

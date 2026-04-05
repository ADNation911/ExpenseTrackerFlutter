import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/finance_category.dart';
import '../models/finance_snapshot.dart';
import '../models/transaction_entry.dart';
import '../state/finance_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/companion_card.dart';
import '../widgets/empty_state_view.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final snapshot = context.watch<FinanceStore>().snapshot;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Insights',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Useful signals, not information overload. These summaries turn raw entries into patterns you can act on.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (!snapshot.hasTransactions)
            const CompanionCard(
              child: EmptyStateView(
                icon: Icons.insights_outlined,
                title: 'Insights will appear here',
                subtitle:
                    'Once a few transactions are logged, this screen will highlight your strongest patterns.',
              ),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 380;
                final cardWidth = compact
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 12) / 2;
                final topCategory =
                    FinanceCategories.resolve(snapshot.highestSpendingCategory);
                final changeIsUp = snapshot.weeklyComparison.delta > 0;
                final weeklyDelta = AppFormatters.percentage(
                  snapshot.weeklyComparison.deltaPercent.abs(),
                );

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: CompanionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: topCategory.color.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                topCategory.icon,
                                color: topCategory.color,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Highest spend',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.highestSpendingCategory,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppFormatters.currency(snapshot.highestSpendingAmount),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: topCategory.color),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CompanionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: (changeIsUp
                                        ? AppThemeColors.rose
                                        : AppThemeColors.mint)
                                    .withOpacity(0.14),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                changeIsUp
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                color: changeIsUp
                                    ? AppThemeColors.rose
                                    : AppThemeColors.mint,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Week vs last week',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              changeIsUp ? 'Spending is up' : 'Spending is down',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              weeklyDelta,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: changeIsUp
                                        ? AppThemeColors.rose
                                        : AppThemeColors.mint,
                                  ),
                            ),
                          ],
                        ),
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
                  Text(
                    'Monthly net trend',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A quick read on how each recent month landed after income and expenses balanced out.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  _MonthlyTrendList(points: snapshot.monthlyTrend),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CompanionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending by category',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (snapshot.categoryBreakdown.isEmpty)
                    const EmptyStateView(
                      icon: Icons.pie_chart_outline_rounded,
                      title: 'No expense categories yet',
                      subtitle:
                          'Add expense entries to reveal where most of the month is going.',
                    )
                  else
                    CategoryBreakdown(
                      categories: snapshot.categoryBreakdown,
                      maxItems: snapshot.categoryBreakdown.length,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CompanionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Behavior snapshot',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _BehaviorTile(
                        label: 'Most frequent type',
                        value: snapshot.mostFrequentTransactionType?.label ??
                            'No data',
                      ),
                      _BehaviorTile(
                        label: 'Entries this month',
                        value: snapshot.transactionsThisMonth.toString(),
                      ),
                      _BehaviorTile(
                        label: 'Average expense',
                        value: AppFormatters.currency(snapshot.averageExpense),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MonthlyTrendList extends StatelessWidget {
  const _MonthlyTrendList({required this.points});

  final List<MonthlyTrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxNet = points.isEmpty
        ? 1.0
        : points.map((point) => point.net.abs()).reduce(math.max);

    return Column(
      children: points
          .map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    child: Text(
                      point.label,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Stack(
                        children: [
                          Container(
                            height: 12,
                            color: AppThemeColors.border,
                          ),
                          FractionallySizedBox(
                            widthFactor: maxNet == 0
                                ? 0.0
                                : (point.net.abs() / maxNet)
                                    .clamp(0.0, 1.0)
                                    .toDouble(),
                            child: Container(
                              height: 12,
                              color: point.net >= 0
                                  ? AppThemeColors.mint
                                  : AppThemeColors.rose,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppFormatters.signedCurrency(point.net),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: point.net >= 0
                              ? AppThemeColors.mint
                              : AppThemeColors.rose,
                        ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _BehaviorTile extends StatelessWidget {
  const _BehaviorTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppThemeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/finance_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/companion_card.dart';
import '../widgets/goal_progress_ring.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({
    super.key,
    required this.onEditGoal,
  });

  final VoidCallback onEditGoal;

  @override
  Widget build(BuildContext context) {
    final snapshot = context.watch<FinanceStore>().snapshot;
    final remaining = (snapshot.monthlySavingsTarget - snapshot.monthlySavings)
        .clamp(0, double.infinity);
    final streakProgress = snapshot.noSpendStreakTarget == 0
        ? 1.0
        : (snapshot.currentNoSpendStreak / snapshot.noSpendStreakTarget)
            .clamp(0.0, 1.0)
            .toDouble();

    final savingsMessage = snapshot.isSavingsGoalReached
        ? 'Goal reached. Everything you save from here is bonus breathing room.'
        : snapshot.monthlySavings <= 0
            ? 'The month is still warming up. A few lighter spend days will restart progress.'
            : 'You are ${AppFormatters.currency(remaining)} away from your monthly target.';

    final streakMessage = snapshot.isStreakGoalReached
        ? 'Challenge completed. Keep the streak going if the rhythm still feels good.'
        : '${snapshot.noSpendStreakTarget - snapshot.currentNoSpendStreak} more no-spend day(s) to hit this challenge.';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goals & challenge',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'A simple monthly target, paired with a streak challenge, keeps the app feeling supportive instead of heavy.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 380;
                final content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly savings target',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppFormatters.currency(snapshot.monthlySavingsTarget),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Saved so far: ${AppFormatters.currency(snapshot.monthlySavings)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppThemeColors.coral,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      savingsMessage,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: onEditGoal,
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Adjust challenge'),
                    ),
                  ],
                );

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GoalProgressRing(
                          progress: snapshot.monthlySavingsProgress,
                          label: AppFormatters.percentage(
                            snapshot.monthlySavingsProgress,
                          ),
                          color: AppThemeColors.coral,
                        ),
                      ),
                      const SizedBox(height: 18),
                      content,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: content),
                    const SizedBox(width: 16),
                    GoalProgressRing(
                      progress: snapshot.monthlySavingsProgress,
                      label: AppFormatters.percentage(
                        snapshot.monthlySavingsProgress,
                      ),
                      color: AppThemeColors.coral,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No-spend streak challenge',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppThemeColors.pine.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppThemeColors.pine,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${snapshot.currentNoSpendStreak} current day(s), aiming for ${snapshot.noSpendStreakTarget}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: streakProgress,
                    minHeight: 12,
                    backgroundColor: AppThemeColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppThemeColors.pine,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  streakMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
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
                  'How this helps',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                const _GoalTip(
                  icon: Icons.visibility_outlined,
                  title: 'Savings stay visible',
                  description:
                      'The target keeps your month focused without forcing the app into strict budgeting territory.',
                ),
                const SizedBox(height: 14),
                const _GoalTip(
                  icon: Icons.self_improvement_rounded,
                  title: 'Streaks reward restraint',
                  description:
                      'The no-spend challenge makes progress feel tangible even on days when income does not change.',
                ),
                const SizedBox(height: 14),
                const _GoalTip(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Easy to adjust',
                  description:
                      'The challenge can flex with busier or lighter months, so it stays realistic.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalTip extends StatelessWidget {
  const _GoalTip({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppThemeColors.coral.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppThemeColors.coral),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(description, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

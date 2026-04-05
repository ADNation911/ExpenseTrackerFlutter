import 'package:flutter_test/flutter_test.dart';

import 'package:personal_finance_companion/models/money_goal.dart';
import 'package:personal_finance_companion/models/transaction_entry.dart';
import 'package:personal_finance_companion/services/insight_engine.dart';

void main() {
  group('InsightEngine', () {
    test('builds savings, category, and streak insights from transactions', () {
      final now = DateTime(2026, 4, 3);
      final transactions = [
        TransactionEntry(
          id: 'salary',
          amount: 3000,
          type: TransactionType.income,
          category: 'Salary',
          date: DateTime(2026, 4, 1, 9),
          notes: 'Main salary',
        ),
        TransactionEntry(
          id: 'groceries',
          amount: 120,
          type: TransactionType.expense,
          category: 'Groceries',
          date: DateTime(2026, 4, 1, 18),
          notes: 'Weekly shop',
        ),
        TransactionEntry(
          id: 'transport',
          amount: 40,
          type: TransactionType.expense,
          category: 'Transport',
          date: DateTime(2026, 3, 30, 8),
          notes: 'Metro top up',
        ),
        TransactionEntry(
          id: 'freelance',
          amount: 250,
          type: TransactionType.income,
          category: 'Freelance',
          date: DateTime(2026, 4, 2, 13),
          notes: 'Landing page work',
        ),
      ];

      final snapshot = InsightEngine.buildSnapshot(
        transactions,
        const MoneyGoal(
          monthlySavingsTarget: 1000,
          noSpendStreakTarget: 3,
        ),
        now,
      );

      expect(snapshot.balance, 3090);
      expect(snapshot.monthlySavings, 3130);
      expect(snapshot.highestSpendingCategory, 'Groceries');
      expect(snapshot.currentNoSpendStreak, 2);
      expect(snapshot.isSavingsGoalReached, isTrue);
      expect(snapshot.monthlySavingsProgress, 1.0);
      expect(snapshot.weeklyTrend.length, 7);
    });
  });
}

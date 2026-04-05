import 'transaction_entry.dart';

class FinanceSnapshot {
  const FinanceSnapshot({
    required this.balance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.monthlySavings,
    required this.monthlySavingsTarget,
    required this.monthlySavingsProgress,
    required this.currentNoSpendStreak,
    required this.noSpendStreakTarget,
    required this.weeklyTrend,
    required this.categoryBreakdown,
    required this.weeklyComparison,
    required this.monthlyTrend,
    required this.highestSpendingCategory,
    required this.highestSpendingAmount,
    required this.mostFrequentTransactionType,
    required this.mostFrequentTransactionCount,
    required this.transactionsThisMonth,
    required this.averageExpense,
  });

  final double balance;
  final double totalIncome;
  final double totalExpenses;
  final double monthlySavings;
  final double monthlySavingsTarget;
  final double monthlySavingsProgress;
  final int currentNoSpendStreak;
  final int noSpendStreakTarget;
  final List<DailySpendPoint> weeklyTrend;
  final List<CategorySpend> categoryBreakdown;
  final WeeklyComparison weeklyComparison;
  final List<MonthlyTrendPoint> monthlyTrend;
  final String highestSpendingCategory;
  final double highestSpendingAmount;
  final TransactionType? mostFrequentTransactionType;
  final int mostFrequentTransactionCount;
  final int transactionsThisMonth;
  final double averageExpense;

  bool get hasTransactions => totalIncome > 0 || totalExpenses > 0;
  bool get isSavingsGoalReached => monthlySavings >= monthlySavingsTarget;
  bool get isStreakGoalReached => currentNoSpendStreak >= noSpendStreakTarget;
}

class DailySpendPoint {
  const DailySpendPoint({
    required this.label,
    required this.amount,
    required this.day,
  });

  final String label;
  final double amount;
  final DateTime day;
}

class CategorySpend {
  const CategorySpend({
    required this.category,
    required this.amount,
    required this.share,
  });

  final String category;
  final double amount;
  final double share;
}

class WeeklyComparison {
  const WeeklyComparison({
    required this.currentWeek,
    required this.previousWeek,
  });

  final double currentWeek;
  final double previousWeek;

  double get delta => currentWeek - previousWeek;

  double get deltaPercent {
    if (previousWeek == 0) {
      return currentWeek == 0 ? 0 : 1;
    }
    return delta / previousWeek;
  }
}

class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.label,
    required this.net,
    required this.income,
    required this.expenses,
    required this.month,
  });

  final String label;
  final double net;
  final double income;
  final double expenses;
  final DateTime month;
}


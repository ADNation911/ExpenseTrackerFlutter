import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../models/finance_snapshot.dart';
import '../models/money_goal.dart';
import '../models/transaction_entry.dart';

class InsightEngine {
  static final DateFormat _weekdayFormat = DateFormat('E');
  static final DateFormat _monthFormat = DateFormat('MMM');

  static FinanceSnapshot buildSnapshot(
    List<TransactionEntry> transactions,
    MoneyGoal goal,
    DateTime now,
  ) {
    var totalIncome = 0.0;
    var totalExpenses = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpenses += transaction.amount;
      }
    }

    final currentMonthTransactions = transactions
        .where((transaction) => _isSameMonth(transaction.date, now))
        .toList();

    var monthIncome = 0.0;
    var monthExpense = 0.0;
    final transactionTypeCounts = <TransactionType, int>{};
    var expenseCount = 0;

    for (final transaction in currentMonthTransactions) {
      transactionTypeCounts.update(
        transaction.type,
        (value) => value + 1,
        ifAbsent: () => 1,
      );

      if (transaction.type == TransactionType.income) {
        monthIncome += transaction.amount;
      } else {
        monthExpense += transaction.amount;
        expenseCount += 1;
      }
    }

    final monthlySavings = monthIncome - monthExpense;
    final monthlyProgress = goal.monthlySavingsTarget == 0
        ? 1.0
        : math.max(0, monthlySavings / goal.monthlySavingsTarget)
            .clamp(0, 1)
            .toDouble();

    final typeEntries = transactionTypeCounts.entries.toList()
      ..sort((left, right) => right.value.compareTo(left.value));
    final categoryBreakdown = _buildCategoryBreakdown(transactions, now);

    return FinanceSnapshot(
      balance: totalIncome - totalExpenses,
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      monthlySavings: monthlySavings,
      monthlySavingsTarget: goal.monthlySavingsTarget,
      monthlySavingsProgress: monthlyProgress,
      currentNoSpendStreak: _buildNoSpendStreak(transactions, now),
      noSpendStreakTarget: goal.noSpendStreakTarget,
      weeklyTrend: _buildWeeklyTrend(transactions, now),
      categoryBreakdown: categoryBreakdown,
      weeklyComparison: _buildWeeklyComparison(transactions, now),
      monthlyTrend: _buildMonthlyTrend(transactions, now),
      highestSpendingCategory: categoryBreakdown.isNotEmpty
          ? categoryBreakdown.first.category
          : 'No expenses yet',
      highestSpendingAmount:
          categoryBreakdown.isNotEmpty ? categoryBreakdown.first.amount : 0,
      mostFrequentTransactionType:
          typeEntries.isNotEmpty ? typeEntries.first.key : null,
      mostFrequentTransactionCount:
          typeEntries.isNotEmpty ? typeEntries.first.value : 0,
      transactionsThisMonth: currentMonthTransactions.length,
      averageExpense: expenseCount == 0 ? 0 : monthExpense / expenseCount,
    );
  }

  static List<DailySpendPoint> _buildWeeklyTrend(
    List<TransactionEntry> transactions,
    DateTime now,
  ) {
    final trend = <DailySpendPoint>[];

    for (var index = 6; index >= 0; index--) {
      final day = _startOfDay(now.subtract(Duration(days: index)));
      final amount = transactions
          .where(
            (transaction) =>
                transaction.type == TransactionType.expense &&
                _isSameDay(transaction.date, day),
          )
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      trend.add(
        DailySpendPoint(
          label: _weekdayFormat.format(day).substring(0, 1),
          amount: amount,
          day: day,
        ),
      );
    }

    return trend;
  }

  static List<CategorySpend> _buildCategoryBreakdown(
    List<TransactionEntry> transactions,
    DateTime now,
  ) {
    final grouped = <String, double>{};
    var total = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense &&
          _isSameMonth(transaction.date, now)) {
        grouped.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
        total += transaction.amount;
      }
    }

    final categories = grouped.entries
        .map(
          (entry) => CategorySpend(
            category: entry.key,
            amount: entry.value,
            share: total == 0 ? 0 : entry.value / total,
          ),
        )
        .toList()
      ..sort((left, right) => right.amount.compareTo(left.amount));

    return categories;
  }

  static WeeklyComparison _buildWeeklyComparison(
    List<TransactionEntry> transactions,
    DateTime now,
  ) {
    final currentStart = _startOfDay(now.subtract(const Duration(days: 6)));
    final currentEnd = _startOfDay(now);
    final previousStart = currentStart.subtract(const Duration(days: 7));
    final previousEnd = currentStart.subtract(const Duration(days: 1));

    double expensesBetween(DateTime start, DateTime end) {
      return transactions
          .where(
            (transaction) =>
                transaction.type == TransactionType.expense &&
                !_startOfDay(transaction.date).isBefore(start) &&
                !_startOfDay(transaction.date).isAfter(end),
          )
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);
    }

    return WeeklyComparison(
      currentWeek: expensesBetween(currentStart, currentEnd),
      previousWeek: expensesBetween(previousStart, previousEnd),
    );
  }

  static List<MonthlyTrendPoint> _buildMonthlyTrend(
    List<TransactionEntry> transactions,
    DateTime now,
  ) {
    final trend = <MonthlyTrendPoint>[];

    for (var offset = 3; offset >= 0; offset--) {
      final month = DateTime(now.year, now.month - offset, 1);
      var income = 0.0;
      var expenses = 0.0;

      for (final transaction in transactions) {
        if (_isSameMonth(transaction.date, month)) {
          if (transaction.type == TransactionType.income) {
            income += transaction.amount;
          } else {
            expenses += transaction.amount;
          }
        }
      }

      trend.add(
        MonthlyTrendPoint(
          label: _monthFormat.format(month),
          net: income - expenses,
          income: income,
          expenses: expenses,
          month: month,
        ),
      );
    }

    return trend;
  }

  static int _buildNoSpendStreak(
    List<TransactionEntry> transactions,
    DateTime now,
  ) {
    if (transactions.isEmpty) {
      return 0;
    }

    final earliestDay = transactions
        .map((transaction) => _startOfDay(transaction.date))
        .reduce((left, right) => left.isBefore(right) ? left : right);

    final expenseDayKeys = transactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .map((transaction) => _dayKey(transaction.date))
        .toSet();

    final today = _startOfDay(now);
    final maxLookback = today.difference(earliestDay).inDays + 1;

    var streak = 0;
    for (var index = 0; index < maxLookback; index++) {
      final day = today.subtract(Duration(days: index));
      if (expenseDayKeys.contains(_dayKey(day))) {
        break;
      }
      streak += 1;
    }

    return streak;
  }

  static bool _isSameMonth(DateTime left, DateTime right) {
    return left.year == right.year && left.month == right.month;
  }

  static bool _isSameDay(DateTime left, DateTime right) {
    final leftDay = _startOfDay(left);
    final rightDay = _startOfDay(right);
    return leftDay == rightDay;
  }

  static DateTime _startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String _dayKey(DateTime date) {
    final day = _startOfDay(date);
    return '${day.year}-${day.month}-${day.day}';
  }
}


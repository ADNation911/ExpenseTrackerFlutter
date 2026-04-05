import '../models/money_goal.dart';
import '../models/transaction_entry.dart';

class MockSeedData {
  static MoneyGoal get defaultGoal => MoneyGoal.defaults();

  static List<TransactionEntry> starterTransactions(DateTime now) {
    final currentMonthStart = DateTime(now.year, now.month, 1, 9);
    final previousMonthStart = DateTime(now.year, now.month - 1, 1, 9);

    return [
      TransactionEntry(
        id: 'seed-salary-prev',
        amount: 3200,
        type: TransactionType.income,
        category: 'Salary',
        date: previousMonthStart.add(const Duration(days: 1)),
        notes: 'Primary pay cycle',
      ),
      TransactionEntry(
        id: 'seed-rent-prev',
        amount: 1180,
        type: TransactionType.expense,
        category: 'Housing',
        date: previousMonthStart.add(const Duration(days: 3, hours: 11)),
        notes: 'Monthly rent',
      ),
      TransactionEntry(
        id: 'seed-grocery-prev',
        amount: 92,
        type: TransactionType.expense,
        category: 'Groceries',
        date: previousMonthStart.add(const Duration(days: 6, hours: 18)),
        notes: 'Weekly grocery refill',
      ),
      TransactionEntry(
        id: 'seed-dining-prev',
        amount: 36,
        type: TransactionType.expense,
        category: 'Dining',
        date: previousMonthStart.add(const Duration(days: 10, hours: 19)),
        notes: 'Dinner with friends',
      ),
      TransactionEntry(
        id: 'seed-transport-prev',
        amount: 22,
        type: TransactionType.expense,
        category: 'Transport',
        date: previousMonthStart.add(const Duration(days: 14, hours: 8)),
        notes: 'Metro card top-up',
      ),
      TransactionEntry(
        id: 'seed-entertainment-prev',
        amount: 19,
        type: TransactionType.expense,
        category: 'Entertainment',
        date: previousMonthStart.add(const Duration(days: 18, hours: 20)),
        notes: 'Streaming renewal',
      ),
      TransactionEntry(
        id: 'seed-shopping-prev',
        amount: 64,
        type: TransactionType.expense,
        category: 'Shopping',
        date: previousMonthStart.add(const Duration(days: 23, hours: 17)),
        notes: 'Running socks and basics',
      ),
      TransactionEntry(
        id: 'seed-salary-current',
        amount: 3200,
        type: TransactionType.income,
        category: 'Salary',
        date: currentMonthStart,
        notes: 'Primary pay cycle',
      ),
      TransactionEntry(
        id: 'seed-grocery-current',
        amount: 71,
        type: TransactionType.expense,
        category: 'Groceries',
        date: currentMonthStart.add(const Duration(hours: 9)),
        notes: 'Fresh produce and pantry items',
      ),
      TransactionEntry(
        id: 'seed-freelance-current',
        amount: 240,
        type: TransactionType.income,
        category: 'Freelance',
        date: currentMonthStart.add(const Duration(days: 1, hours: 14)),
        notes: 'Landing page revision project',
      ),
      TransactionEntry(
        id: 'seed-bills-recent',
        amount: 46,
        type: TransactionType.expense,
        category: 'Bills',
        date: now.subtract(const Duration(days: 4)),
        notes: 'Phone bill',
      ),
      TransactionEntry(
        id: 'seed-grocery-recent',
        amount: 58,
        type: TransactionType.expense,
        category: 'Groceries',
        date: now.subtract(const Duration(days: 5)),
        notes: 'Weekend groceries',
      ),
      TransactionEntry(
        id: 'seed-dining-recent',
        amount: 29,
        type: TransactionType.expense,
        category: 'Dining',
        date: now.subtract(const Duration(days: 7)),
        notes: 'Coffee and lunch meetup',
      ),
    ];
  }
}


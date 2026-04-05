import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/money_goal.dart';
import '../models/transaction_entry.dart';
import 'mock_seed.dart';

class FinanceDataBundle {
  const FinanceDataBundle({
    required this.transactions,
    required this.goal,
    this.recoveryMessage,
  });

  final List<TransactionEntry> transactions;
  final MoneyGoal goal;
  final String? recoveryMessage;
}

class FinanceRepository {
  static const String _transactionsKey = 'finance_transactions_v1';
  static const String _goalKey = 'finance_goal_v1';

  Future<FinanceDataBundle> loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final rawTransactions = preferences.getString(_transactionsKey);
    final rawGoal = preferences.getString(_goalKey);

    String? recoveryMessage;
    final goal = _loadGoal(
      rawGoal,
      onRecover: () {
        recoveryMessage ??=
            'Saved goal settings were reset because the stored data was invalid.';
      },
    );

    final transactions = _loadTransactions(
      rawTransactions,
      onRecover: () {
        recoveryMessage ??=
            'Saved transactions were restored to starter data because the stored data was invalid.';
      },
    );

    if (rawTransactions == null || recoveryMessage != null) {
      await saveTransactions(transactions);
    }

    if (rawGoal == null || recoveryMessage != null) {
      await saveGoal(goal);
    }

    return FinanceDataBundle(
      transactions: transactions,
      goal: goal,
      recoveryMessage: recoveryMessage,
    );
  }

  Future<void> saveTransactions(List<TransactionEntry> transactions) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      transactions.map((transaction) => transaction.toJson()).toList(),
    );
    final didSave = await preferences.setString(_transactionsKey, encoded);
    if (!didSave) {
      throw Exception('Unable to save transactions');
    }
  }

  Future<void> saveGoal(MoneyGoal goal) async {
    final preferences = await SharedPreferences.getInstance();
    final didSave = await preferences.setString(
      _goalKey,
      jsonEncode(goal.toJson()),
    );
    if (!didSave) {
      throw Exception('Unable to save goal settings');
    }
  }

  MoneyGoal _loadGoal(String? rawGoal, {required void Function() onRecover}) {
    if (rawGoal == null) {
      return MockSeedData.defaultGoal;
    }

    try {
      return MoneyGoal.fromJson(
        Map<String, dynamic>.from(jsonDecode(rawGoal) as Map),
      );
    } catch (_) {
      onRecover();
      return MockSeedData.defaultGoal;
    }
  }

  List<TransactionEntry> _loadTransactions(
    String? rawTransactions, {
    required void Function() onRecover,
  }) {
    if (rawTransactions == null) {
      return MockSeedData.starterTransactions(DateTime.now());
    }

    try {
      return (jsonDecode(rawTransactions) as List<dynamic>)
          .map(
            (item) => TransactionEntry.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      onRecover();
      return MockSeedData.starterTransactions(DateTime.now());
    }
  }
}


import 'package:flutter/material.dart';

import 'transaction_entry.dart';

class FinanceCategory {
  const FinanceCategory({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

class FinanceCategories {
  static const FinanceCategory fallback = FinanceCategory(
    name: 'General',
    icon: Icons.wallet_rounded,
    color: Color(0xFF5E6C84),
  );

  static const List<FinanceCategory> income = [
    FinanceCategory(
      name: 'Salary',
      icon: Icons.payments_rounded,
      color: Color(0xFF2D7A66),
    ),
    FinanceCategory(
      name: 'Freelance',
      icon: Icons.work_history_rounded,
      color: Color(0xFF3F8A70),
    ),
    FinanceCategory(
      name: 'Gift',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF7F9358),
    ),
    FinanceCategory(
      name: 'Refund',
      icon: Icons.assignment_return_rounded,
      color: Color(0xFF4E9B89),
    ),
  ];

  static const List<FinanceCategory> expense = [
    FinanceCategory(
      name: 'Groceries',
      icon: Icons.shopping_basket_rounded,
      color: Color(0xFFCA7C38),
    ),
    FinanceCategory(
      name: 'Dining',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFD26A4C),
    ),
    FinanceCategory(
      name: 'Transport',
      icon: Icons.commute_rounded,
      color: Color(0xFF6A8CAF),
    ),
    FinanceCategory(
      name: 'Bills',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFF8A6D91),
    ),
    FinanceCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFB05365),
    ),
    FinanceCategory(
      name: 'Entertainment',
      icon: Icons.movie_rounded,
      color: Color(0xFF7B7DDA),
    ),
    FinanceCategory(
      name: 'Housing',
      icon: Icons.home_rounded,
      color: Color(0xFF8F6A46),
    ),
    FinanceCategory(
      name: 'Wellness',
      icon: Icons.spa_rounded,
      color: Color(0xFF4E8B7D),
    ),
  ];

  static List<FinanceCategory> forType(TransactionType type) {
    return type == TransactionType.income ? income : expense;
  }

  static FinanceCategory resolve(String name) {
    final all = [...income, ...expense];
    for (final category in all) {
      if (category.name.toLowerCase() == name.toLowerCase()) {
        return category;
      }
    }
    return fallback;
  }

  static List<String> get allNames => [
        ...income.map((category) => category.name),
        ...expense.map((category) => category.name),
      ];
}


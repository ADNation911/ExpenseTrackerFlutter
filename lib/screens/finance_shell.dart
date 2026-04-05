import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/money_goal.dart';
import '../models/transaction_entry.dart';
import '../state/finance_store.dart';
import '../theme/app_theme.dart';
import '../widgets/goal_settings_sheet.dart';
import '../widgets/transaction_form_sheet.dart';
import 'dashboard_screen.dart';
import 'goals_screen.dart';
import 'insights_screen.dart';
import 'transactions_screen.dart';

class FinanceShell extends StatefulWidget {
  const FinanceShell({super.key});

  @override
  State<FinanceShell> createState() => _FinanceShellState();
}

class _FinanceShellState extends State<FinanceShell> {
  int _selectedIndex = 0;
  String? _lastError;

  Future<void> _openCreateTransaction() async {
    await showTransactionFormSheet(
      context,
      onSubmit: (transaction) {
        return context.read<FinanceStore>().addTransaction(transaction);
      },
    );
  }

  Future<void> _openEditTransaction(TransactionEntry transaction) async {
    await showTransactionFormSheet(
      context,
      initialTransaction: transaction,
      onSubmit: (updatedTransaction) {
        return context.read<FinanceStore>().updateTransaction(updatedTransaction);
      },
    );
  }

  Future<void> _openGoalSettings(MoneyGoal goal) async {
    await showGoalSettingsSheet(
      context,
      initialGoal: goal,
      onSubmit: (updatedGoal) {
        return context.read<FinanceStore>().updateGoal(updatedGoal);
      },
    );
  }

  void _showErrorIfNeeded(String? errorMessage) {
    if (errorMessage == null) {
      _lastError = null;
      return;
    }

    if (errorMessage == _lastError) {
      return;
    }

    _lastError = errorMessage;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage)));
      context.read<FinanceStore>().clearError();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceStore>();
    _showErrorIfNeeded(store.errorMessage);

    if (store.isLoading) {
      return Scaffold(
        backgroundColor: AppThemeColors.sand,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 18),
              Text(
                'Restoring your money snapshot...',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }

    final screens = [
      DashboardScreen(
        onAddTransaction: _openCreateTransaction,
        onOpenTransactions: () {
          setState(() {
            _selectedIndex = 1;
          });
        },
        onOpenInsights: () {
          setState(() {
            _selectedIndex = 3;
          });
        },
      ),
      TransactionsScreen(
        onAddTransaction: _openCreateTransaction,
        onEditTransaction: _openEditTransaction,
      ),
      GoalsScreen(
        onEditGoal: () => _openGoalSettings(store.goal),
      ),
      const InsightsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppThemeColors.sand,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) {
          setState(() {
            _selectedIndex = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(store.goal),
    );
  }

  Widget? _buildFloatingActionButton(MoneyGoal goal) {
    switch (_selectedIndex) {
      case 0:
      case 1:
        return FloatingActionButton.extended(
          onPressed: _openCreateTransaction,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Log entry'),
        );
      case 2:
        return FloatingActionButton.extended(
          onPressed: () => _openGoalSettings(goal),
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Adjust goal'),
        );
      default:
        return null;
    }
  }
}


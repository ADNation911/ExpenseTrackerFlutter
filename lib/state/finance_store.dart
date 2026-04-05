import 'package:flutter/foundation.dart';

import '../data/finance_repository.dart';
import '../data/mock_seed.dart';
import '../models/finance_snapshot.dart';
import '../models/money_goal.dart';
import '../models/transaction_entry.dart';
import '../services/insight_engine.dart';

class FinanceStore extends ChangeNotifier {
  FinanceStore({required this.repository});

  final FinanceRepository repository;

  List<TransactionEntry> _transactions = [];
  MoneyGoal _goal = MoneyGoal.defaults();
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  TransactionType? _typeFilter;
  String? _categoryFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<TransactionEntry> get transactions => List.unmodifiable(_transactions);
  MoneyGoal get goal => _goal;
  String get searchQuery => _searchQuery;
  TransactionType? get typeFilter => _typeFilter;
  String? get categoryFilter => _categoryFilter;
  FinanceSnapshot get snapshot =>
      InsightEngine.buildSnapshot(_transactions, _goal, DateTime.now());

  List<TransactionEntry> get recentTransactions {
    return _transactions.take(5).toList();
  }

  List<TransactionEntry> get filteredTransactions {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _transactions.where((transaction) {
      if (_typeFilter != null && transaction.type != _typeFilter) {
        return false;
      }

      if (_categoryFilter != null && transaction.category != _categoryFilter) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      final haystack = [
        transaction.category,
        transaction.notes,
        transaction.type.label,
      ].join(' ').toLowerCase();

      return haystack.contains(normalizedQuery);
    }).toList();
  }

  bool get hasActiveFilters {
    return _searchQuery.isNotEmpty ||
        _typeFilter != null ||
        _categoryFilter != null;
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await repository.loadData();
      _transactions = _sortTransactions(data.transactions);
      _goal = data.goal;
      _errorMessage = data.recoveryMessage;
    } catch (_) {
      _transactions = _sortTransactions(
        MockSeedData.starterTransactions(DateTime.now()),
      );
      _goal = MockSeedData.defaultGoal;
      _errorMessage =
          'We could not restore local data, so starter activity is being shown instead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionEntry transaction) async {
    final next = _sortTransactions([..._transactions, transaction]);
    _transactions = next;
    notifyListeners();
    await _persistTransactions(next);
  }

  Future<void> updateTransaction(TransactionEntry transaction) async {
    final next = _sortTransactions(
      _transactions
          .map((item) => item.id == transaction.id ? transaction : item)
          .toList(),
    );
    _transactions = next;
    notifyListeners();
    await _persistTransactions(next);
  }

  Future<void> deleteTransaction(String id) async {
    final next =
        _sortTransactions(_transactions.where((item) => item.id != id).toList());
    _transactions = next;
    notifyListeners();
    await _persistTransactions(next);
  }

  Future<void> updateGoal(MoneyGoal goal) async {
    _goal = goal;
    notifyListeners();

    try {
      await repository.saveGoal(goal);
    } catch (_) {
      _errorMessage =
          'Goal settings could not be saved locally. Please try again.';
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _typeFilter = null;
    _categoryFilter = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  List<TransactionEntry> _sortTransactions(List<TransactionEntry> transactions) {
    final sorted = [...transactions]
      ..sort((left, right) => right.date.compareTo(left.date));
    return sorted;
  }

  Future<void> _persistTransactions(List<TransactionEntry> next) async {
    try {
      await repository.saveTransactions(next);
    } catch (_) {
      _errorMessage =
          'Transaction changes could not be saved locally. Please try again.';
      notifyListeners();
    }
  }
}


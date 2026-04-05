import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/finance_category.dart';
import '../models/transaction_entry.dart';
import '../state/finance_store.dart';
import '../theme/app_theme.dart';
import '../widgets/companion_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/transaction_list_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.onAddTransaction,
    required this.onEditTransaction,
  });

  final Future<void> Function() onAddTransaction;
  final Future<void> Function(TransactionEntry transaction) onEditTransaction;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<FinanceStore>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDelete() async {
    final decision = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete transaction?'),
          content: const Text(
            'This entry will be removed from your local history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return decision ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceStore>();
    final transactions = store.filteredTransactions;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transactions',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Track entries quickly, then search and filter them when you want to zoom into a habit.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          CompanionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: store.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search notes, type, or category',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Type',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: store.typeFilter == null,
                      onSelected: (_) => store.setTypeFilter(null),
                    ),
                    FilterChip(
                      label: const Text('Income'),
                      selected: store.typeFilter == TransactionType.income,
                      onSelected: (_) => store.setTypeFilter(
                        store.typeFilter == TransactionType.income
                            ? null
                            : TransactionType.income,
                      ),
                    ),
                    FilterChip(
                      label: const Text('Expense'),
                      selected: store.typeFilter == TransactionType.expense,
                      onSelected: (_) => store.setTypeFilter(
                        store.typeFilter == TransactionType.expense
                            ? null
                            : TransactionType.expense,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All categories'),
                      selected: store.categoryFilter == null,
                      onSelected: (_) => store.setCategoryFilter(null),
                    ),
                    ...FinanceCategories.allNames.map(
                      (category) => FilterChip(
                        label: Text(category),
                        selected: store.categoryFilter == category,
                        onSelected: (_) => store.setCategoryFilter(
                          store.categoryFilter == category ? null : category,
                        ),
                      ),
                    ),
                  ],
                ),
                if (store.hasActiveFilters) ...[
                  const SizedBox(height: 14),
                  TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      store.clearFilters();
                    },
                    icon: const Icon(Icons.filter_alt_off_rounded),
                    label: const Text('Clear filters'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${transactions.length} matching entries',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (transactions.isEmpty)
            CompanionCard(
              child: EmptyStateView(
                icon: store.transactions.isEmpty
                    ? Icons.receipt_long_outlined
                    : Icons.search_off_rounded,
                title: store.transactions.isEmpty
                    ? 'No transactions yet'
                    : 'No results match these filters',
                subtitle: store.transactions.isEmpty
                    ? 'Add your first income or expense entry to begin building your habit history.'
                    : 'Try a broader search or clear one of the active filters.',
                actionLabel: store.transactions.isEmpty
                    ? 'Add transaction'
                    : 'Clear filters',
                onAction: store.transactions.isEmpty
                    ? () {
                        widget.onAddTransaction();
                      }
                    : () {
                        _searchController.clear();
                        store.clearFilters();
                      },
              ),
            )
          else
            Column(
              children: transactions
                  .map(
                    (transaction) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey(transaction.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDelete(),
                        onDismissed: (_) {
                          context
                              .read<FinanceStore>()
                              .deleteTransaction(transaction.id);
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(
                            color: AppThemeColors.rose,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                        child: CompanionCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          child: TransactionListTile(
                            transaction: transaction,
                            onTap: () {
                              widget.onEditTransaction(transaction);
                            },
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

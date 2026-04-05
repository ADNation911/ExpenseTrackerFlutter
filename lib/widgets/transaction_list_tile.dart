import 'package:flutter/material.dart';

import '../models/finance_category.dart';
import '../models/transaction_entry.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  final TransactionEntry transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final category = FinanceCategories.resolve(transaction.category);
    final amountColor = transaction.type == TransactionType.income
        ? AppThemeColors.mint
        : AppThemeColors.rose;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category.icon, color: category.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.category,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.notes.isEmpty
                        ? AppFormatters.transactionDate(transaction.date)
                        : '${transaction.notes} • ${AppFormatters.shortDate(transaction.date)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppThemeColors.ink.withOpacity(0.65),
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              transaction.type == TransactionType.income
                  ? '+${AppFormatters.currency(transaction.amount)}'
                  : '-${AppFormatters.currency(transaction.amount)}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: amountColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}


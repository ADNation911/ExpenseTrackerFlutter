import 'package:flutter/material.dart';

import '../models/finance_category.dart';
import '../models/finance_snapshot.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({
    super.key,
    required this.categories,
    this.maxItems = 4,
  });

  final List<CategorySpend> categories;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final visible = categories.take(maxItems).toList();

    return Column(
      children: visible
          .map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _CategoryBreakdownRow(entry: entry),
            ),
          )
          .toList(),
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({required this.entry});

  final CategorySpend entry;

  @override
  Widget build(BuildContext context) {
    final category = FinanceCategories.resolve(entry.category);
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: category.color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(category.icon, color: category.color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    AppFormatters.currency(entry.amount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: entry.share.clamp(0.0, 1.0).toDouble(),
                  minHeight: 9,
                  backgroundColor: AppThemeColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(category.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}




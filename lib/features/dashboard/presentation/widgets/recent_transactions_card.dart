import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../models/dashboard_sample_data.dart';

/// Displays recent sample transactions in a clean, minimal list card.
class RecentTransactionsCard extends StatelessWidget {
  const RecentTransactionsCard({super.key, required this.transactions});

  final List<RecentTransactionData> transactions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Transactions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...List.generate(transactions.length, (index) {
              final tx = transactions[index];
              final isLast = index == transactions.length - 1;
              final amountColor = _amountColor(tx.type, colorScheme);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            tx.icon,
                            size: 18,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${tx.category} • ${tx.dateLabel}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatInr(tx.amountPaise, showPositiveSign: true),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: amountColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: colorScheme.outline.withValues(alpha: 0.25),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _amountColor(SampleTransactionType type, ColorScheme colorScheme) {
    return switch (type) {
      SampleTransactionType.income => AppColors.income,
      SampleTransactionType.investment => AppColors.investment,
      SampleTransactionType.expense => colorScheme.onSurface,
    };
  }
}

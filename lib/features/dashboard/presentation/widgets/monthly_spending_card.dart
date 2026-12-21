import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../models/dashboard_sample_data.dart';

/// Minimal monthly spending breakdown by category.
class MonthlySpendingCard extends StatelessWidget {
  const MonthlySpendingCard({super.key, required this.categories});

  final List<SpendingCategoryData> categories;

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
            Text(
              'Monthly Spending Overview',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            ...List.generate(categories.length, (index) {
              final item = categories[index];
              final isLast = index == categories.length - 1;

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.name, style: theme.textTheme.bodyMedium),
                        Text(
                          formatInr(item.amountPaise),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: item.share,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

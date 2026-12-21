import 'package:material_ui/material_ui.dart';

import 'models/dashboard_sample_data.dart';
import 'widgets/balance_summary_card.dart';
import 'widgets/monthly_spending_card.dart';
import 'widgets/quick_actions_row.dart';
import 'widgets/recent_transactions_card.dart';

/// Dashboard screen displaying monthly summaries, quick actions,
/// spending overview, and recent transactions (Phase 2 UI with sample data).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showComingSoon(BuildContext context, String actionLabel) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('$actionLabel will be implemented in a later phase.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BalanceSummarySection(summary: DashboardSampleData.summary),
        const SizedBox(height: 16),
        QuickActionsRow(
          onAddIncome: () => _showComingSoon(context, 'Add Income'),
          onAddExpense: () => _showComingSoon(context, 'Add Expense'),
        ),
        const SizedBox(height: 16),
        const MonthlySpendingCard(
          categories: DashboardSampleData.spendingOverview,
        ),
        const SizedBox(height: 16),
        const RecentTransactionsCard(
          transactions: DashboardSampleData.recentTransactions,
        ),
      ],
    );
  }
}

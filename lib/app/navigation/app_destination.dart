import 'package:material_ui/material_ui.dart';

import '../../core/database/repositories/account_repository.dart';
import '../../core/database/repositories/category_repository.dart';
import '../../core/database/repositories/savings_repository.dart';
import '../../core/database/repositories/transaction_repository.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/bill_scanner/presentation/bill_scanner_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/debts/presentation/borrowed_lent_screen.dart';
import '../../features/expenses/presentation/expenses_screen.dart';
import '../../features/income/presentation/income_screen.dart';
import '../../features/investments/presentation/investments_screen.dart';
import '../../features/recurring/presentation/recurring_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/savings/presentation/savings_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/wallets/presentation/wallets_screen.dart';

/// All top-level module destinations in PocketTrack.
enum AppDestination {
  dashboard(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    showInBottomNav: true,
  ),
  expenses(
    label: 'Expenses',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    showInBottomNav: true,
  ),
  income(
    label: 'Income',
    icon: Icons.arrow_downward_rounded,
    selectedIcon: Icons.arrow_downward_rounded,
    showInBottomNav: true,
  ),
  wallets(
    label: 'Wallets',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
    showInBottomNav: true,
  ),
  analytics(
    label: 'Analytics',
    icon: Icons.pie_chart_outline_rounded,
    selectedIcon: Icons.pie_chart_rounded,
    showInBottomNav: true,
  ),
  investments(
    label: 'Investments',
    icon: Icons.trending_up_rounded,
    selectedIcon: Icons.trending_up_rounded,
  ),
  savings(
    label: 'Savings',
    icon: Icons.savings_outlined,
    selectedIcon: Icons.savings_rounded,
  ),
  recurring(
    label: 'Recurring',
    icon: Icons.autorenew_rounded,
    selectedIcon: Icons.autorenew_rounded,
  ),
  borrowedLent(
    label: 'Borrowed & Lent',
    icon: Icons.swap_horiz_rounded,
    selectedIcon: Icons.swap_horiz_rounded,
  ),
  billScanner(
    label: 'Bill Scanner',
    icon: Icons.document_scanner_outlined,
    selectedIcon: Icons.document_scanner_rounded,
  ),
  reports(
    label: 'Reports & Export',
    icon: Icons.ios_share_outlined,
    selectedIcon: Icons.ios_share_rounded,
  ),
  settings(
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  );

  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.showInBottomNav = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool showInBottomNav;

  static List<AppDestination> get bottomNavItems =>
      values.where((item) => item.showInBottomNav).toList(growable: false);

  Widget buildScreen({
    required CategoryRepository categoryRepository,
    required AccountRepository accountRepository,
    required TransactionRepository transactionRepository,
    required SavingsRepository savingsRepository,
  }) {
    return switch (this) {
      AppDestination.dashboard => const DashboardScreen(),
      AppDestination.expenses => ExpensesScreen(
        categoryRepository: categoryRepository,
        accountRepository: accountRepository,
        transactionRepository: transactionRepository,
      ),
      AppDestination.income => IncomeScreen(
        categoryRepository: categoryRepository,
        accountRepository: accountRepository,
        transactionRepository: transactionRepository,
      ),
      AppDestination.wallets => WalletsScreen(
        categoryRepository: categoryRepository,
        accountRepository: accountRepository,
        transactionRepository: transactionRepository,
      ),
      AppDestination.analytics => const AnalyticsScreen(),
      AppDestination.investments => InvestmentsScreen(
        categoryRepository: categoryRepository,
        accountRepository: accountRepository,
        transactionRepository: transactionRepository,
      ),
      AppDestination.savings => SavingsScreen(
        savingsRepository: savingsRepository,
      ),
      AppDestination.recurring => const RecurringScreen(),
      AppDestination.borrowedLent => const BorrowedLentScreen(),
      AppDestination.billScanner => const BillScannerScreen(),
      AppDestination.reports => const ReportsScreen(),
      AppDestination.settings => const SettingsScreen(),
    };
  }
}

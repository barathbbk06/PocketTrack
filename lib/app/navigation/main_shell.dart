import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/repositories/account_repository.dart';
import '../../core/database/repositories/category_repository.dart';
import '../../core/database/repositories/savings_repository.dart';
import '../../core/database/repositories/transaction_repository.dart';
import 'app_destination.dart';

/// Primary navigation shell hosting the AppBar, NavigationDrawer, and NavigationBar.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    required this.categoryRepository,
    required this.accountRepository,
    required this.transactionRepository,
    required this.savingsRepository,
  });

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;
  final SavingsRepository savingsRepository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppDestination _current = AppDestination.dashboard;

  void _selectDestination(AppDestination destination) {
    setState(() {
      _current = destination;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomItems = AppDestination.bottomNavItems;
    final bottomIndex = bottomItems.indexOf(_current);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _current == AppDestination.dashboard
              ? AppConstants.appName
              : _current.label,
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: NavigationDrawer(
        selectedIndex: AppDestination.values.indexOf(_current),
        onDestinationSelected: (index) {
          Navigator.of(context).pop();
          _selectDestination(AppDestination.values[index]);
        },
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.14),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Personal Finance (${AppConstants.currencySymbol})',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: 16, endIndent: 16),
          ...AppDestination.values.map(
            (destination) => NavigationDrawerDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _current.buildScreen(
          categoryRepository: widget.categoryRepository,
          accountRepository: widget.accountRepository,
          transactionRepository: widget.transactionRepository,
          savingsRepository: widget.savingsRepository,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomIndex >= 0 ? bottomIndex : 0,
        onDestinationSelected: (index) {
          _selectDestination(bottomItems[index]);
        },
        destinations: bottomItems
            .map(
              (destination) => NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/database/models/account_model.dart';
import '../../../core/database/repositories/account_repository.dart';
import '../../../core/database/repositories/category_repository.dart';
import '../../../core/database/repositories/transaction_repository.dart';
import '../../../core/database/seed/default_data_seeder.dart';
import '../../../core/utils/currency_formatter.dart';
import 'account_detail_screen.dart';
import 'widgets/account_form_sheet.dart';
import 'widgets/transfer_form_sheet.dart';

/// Wallets & Payment Accounts screen backed by Drift SQLite persistence.
class WalletsScreen extends StatefulWidget {
  const WalletsScreen({
    super.key,
    required this.categoryRepository,
    required this.accountRepository,
    required this.transactionRepository,
  });

  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  bool _isLoading = true;
  bool _showArchived = false;
  List<AccountModel> _accounts = const [];
  Map<int, int> _balancesPaise = const {};

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    final seeder = DefaultDataSeeder(
      categoryRepository: widget.categoryRepository,
      accountRepository: widget.accountRepository,
    );
    await seeder.seedWalletDefaultsIfEmpty();
    await _reloadData();
  }

  Future<void> _reloadData() async {
    final accounts = await widget.accountRepository.getAll(
      includeArchived: true,
    );
    final balances = <int, int>{};
    for (final account in accounts) {
      if (account.id != null) {
        balances[account.id!] = await widget.accountRepository.getBalancePaise(
          account.id!,
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _accounts = accounts;
      _balancesPaise = balances;
      _isLoading = false;
    });
  }

  List<AccountModel> get _activeAccounts =>
      _accounts.where((a) => !a.isArchived).toList(growable: false);

  List<AccountModel> get _archivedAccounts =>
      _accounts.where((a) => a.isArchived).toList(growable: false);

  int get _combinedAvailableBalancePaise {
    var total = 0;
    for (final account in _activeAccounts) {
      total += _balancesPaise[account.id] ?? account.initialBalancePaise;
    }
    return total;
  }

  Future<void> _openAddAccount() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => AccountFormSheet(
        onSave: (account) async {
          await widget.accountRepository.create(account);
        },
      ),
    );
    if (saved == true) {
      await _reloadData();
    }
  }

  Future<void> _openTransfer() async {
    final active = _activeAccounts;
    if (active.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least 2 active accounts are required to transfer.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransferFormSheet(
        accounts: active,
        onSave: (transfer) async {
          await widget.transactionRepository.create(transfer);
        },
      ),
    );
    if (saved == true) {
      await _reloadData();
    }
  }

  Future<void> _openAccountDetail(AccountModel account) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => AccountDetailScreen(
          account: account,
          allAccounts: _accounts,
          accountRepository: widget.accountRepository,
          transactionRepository: widget.transactionRepository,
        ),
      ),
    );
    if (changed == true) {
      await _reloadData();
    }
  }

  IconData _accountIcon(AccountType type) {
    return switch (type) {
      AccountType.cash => Icons.payments_outlined,
      AccountType.bank => Icons.account_balance_outlined,
      AccountType.upi => Icons.qr_code_rounded,
      AccountType.other => Icons.account_balance_wallet_outlined,
    };
  }

  String _typeLabel(AccountType type) {
    return switch (type) {
      AccountType.cash => 'Cash',
      AccountType.bank => 'Bank Account',
      AccountType.upi => 'UPI',
      AccountType.other => 'Other',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final active = _activeAccounts;
    final archived = _archivedAccounts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Combined Available Balance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatInr(_combinedAvailableBalancePaise),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _openAddAccount,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Account'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _openTransfer,
                        icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                        label: const Text('Transfer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Active Accounts', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (active.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No active accounts. Tap "Add Account" to create one.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          _AccountsListCard(
            accounts: active,
            balancesPaise: _balancesPaise,
            accountIcon: _accountIcon,
            typeLabel: _typeLabel,
            onTap: _openAccountDetail,
          ),
        if (archived.isNotEmpty) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _showArchived = !_showArchived;
                });
              },
              icon: Icon(
                _showArchived
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 18,
              ),
              label: Text(
                _showArchived
                    ? 'Hide Archived (${archived.length})'
                    : 'Show Archived (${archived.length})',
              ),
            ),
          ),
          if (_showArchived)
            _AccountsListCard(
              accounts: archived,
              balancesPaise: _balancesPaise,
              accountIcon: _accountIcon,
              typeLabel: _typeLabel,
              onTap: _openAccountDetail,
            ),
        ],
      ],
    );
  }
}

class _AccountsListCard extends StatelessWidget {
  const _AccountsListCard({
    required this.accounts,
    required this.balancesPaise,
    required this.accountIcon,
    required this.typeLabel,
    required this.onTap,
  });

  final List<AccountModel> accounts;
  final Map<int, int> balancesPaise;
  final IconData Function(AccountType type) accountIcon;
  final String Function(AccountType type) typeLabel;
  final ValueChanged<AccountModel> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Column(
        children: List.generate(accounts.length, (index) {
          final account = accounts[index];
          final isLast = index == accounts.length - 1;
          final balance =
              balancesPaise[account.id] ?? account.initialBalancePaise;

          return Column(
            children: [
              ListTile(
                onTap: () => onTap(account),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    accountIcon(account.type),
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                title: Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(typeLabel(account.type)),
                trailing: Text(
                  formatInr(balance),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
      ),
    );
  }
}

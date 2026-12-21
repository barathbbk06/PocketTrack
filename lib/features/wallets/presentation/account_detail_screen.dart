import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/database/models/account_model.dart';
import '../../../core/database/models/transaction_model.dart';
import '../../../core/database/repositories/account_repository.dart';
import '../../../core/database/repositories/transaction_repository.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'widgets/account_form_sheet.dart';

/// Displays an account's current balance, edit/archive controls, and transaction history.
class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({
    super.key,
    required this.account,
    required this.allAccounts,
    required this.accountRepository,
    required this.transactionRepository,
  });

  final AccountModel account;
  final List<AccountModel> allAccounts;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  late AccountModel _account;
  int _balancePaise = 0;
  List<TransactionModel> _transactions = const [];
  bool _isLoading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _account = widget.account;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final accountId = _account.id!;
    final freshAccount = await widget.accountRepository.getById(accountId);
    final balance = await widget.accountRepository.getBalancePaise(accountId);
    final txs = await widget.transactionRepository.getByAccount(accountId);

    if (!mounted) {
      return;
    }

    setState(() {
      if (freshAccount != null) {
        _account = freshAccount;
      }
      _balancePaise = balance;
      _transactions = txs;
      _isLoading = false;
    });
  }

  Future<void> _editAccount() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => AccountFormSheet(
        existing: _account,
        onSave: (updated) async {
          await widget.accountRepository.update(updated);
        },
      ),
    );
    if (saved == true) {
      _changed = true;
      await _loadDetails();
    }
  }

  Future<void> _toggleArchive() async {
    final nextArchived = !_account.isArchived;
    await widget.accountRepository.update(
      _account.copyWith(isArchived: nextArchived),
    );
    _changed = true;
    await _loadDetails();
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    if (tx.id == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text('Delete ${tx.title} (${formatInr(tx.amountPaise)})?'),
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
      ),
    );
    if (confirmed == true) {
      await widget.transactionRepository.delete(tx.id!);
      _changed = true;
      await _loadDetails();
    }
  }

  String _accountName(int? id) {
    if (id == null) {
      return 'Account';
    }
    for (final a in widget.allAccounts) {
      if (a.id == id) {
        return a.name;
      }
    }
    return 'Account';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_changed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_account.name),
          actions: [
            IconButton(
              tooltip: 'Edit account',
              onPressed: _editAccount,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: _account.isArchived
                  ? 'Unarchive account'
                  : 'Archive account',
              onPressed: _toggleArchive,
              icon: Icon(
                _account.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _typeLabel(_account.type),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (_account.isArchived)
                                  Text(
                                    'Archived',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatInr(_balancePaise),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Opening balance: ${formatInr(_account.initialBalancePaise)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Transaction History',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (_transactions.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No transactions for this account yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      Card(
                        child: Column(
                          children: List.generate(_transactions.length, (
                            index,
                          ) {
                            final tx = _transactions[index];
                            final isLast = index == _transactions.length - 1;
                            final isIncomingTransfer =
                                tx.type == TransactionType.transfer &&
                                tx.toAccountId == _account.id;
                            final isCredit =
                                tx.type == TransactionType.income ||
                                isIncomingTransfer;

                            final title = switch (tx.type) {
                              TransactionType.transfer =>
                                isIncomingTransfer
                                    ? 'Transfer from ${_accountName(tx.accountId)}'
                                    : 'Transfer to ${_accountName(tx.toAccountId)}',
                              _ => tx.title,
                            };

                            final amountText = isCredit
                                ? '+${formatInr(tx.amountPaise)}'
                                : '-${formatInr(tx.amountPaise)}';
                            final amountColor = isCredit
                                ? AppColors.income
                                : AppColors.expense;

                            return Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    DateFormatter.shortDate(tx.transactionDate),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        amountText,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: amountColor,
                                            ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete transaction',
                                        onPressed: () => _deleteTransaction(tx),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isLast)
                                  Divider(
                                    height: 1,
                                    color: colorScheme.outline.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

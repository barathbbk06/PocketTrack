import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/database/models/account_model.dart';
import '../../../core/database/models/category_model.dart';
import '../../../core/database/models/transaction_model.dart';
import '../../../core/database/repositories/account_repository.dart';
import '../../../core/database/repositories/category_repository.dart';
import '../../../core/database/repositories/transaction_repository.dart';
import '../../../core/database/seed/default_data_seeder.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'widgets/investment_form_sheet.dart';

/// Investments management screen backed by Drift SQLite persistence.
class InvestmentsScreen extends StatefulWidget {
  const InvestmentsScreen({
    super.key,
    required this.categoryRepository,
    required this.accountRepository,
    required this.transactionRepository,
  });

  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  bool _isLoading = true;
  List<CategoryModel> _types = const [];
  List<AccountModel> _accounts = const [];
  List<TransactionModel> _allInvestments = const [];

  int? _selectedTypeId;
  DateTime? _selectedDateFilter;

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
    await seeder.seedInvestmentDefaultsIfEmpty();
    await _reloadData();
  }

  Future<void> _reloadData() async {
    final results = await Future.wait([
      widget.categoryRepository.getAll(type: CategoryType.investment),
      widget.accountRepository.getAll(),
      widget.transactionRepository.getAll(type: TransactionType.investment),
    ]);

    if (!mounted) {
      return;
    }

    setState(() {
      _types = results[0] as List<CategoryModel>;
      _accounts = results[1] as List<AccountModel>;
      _allInvestments = results[2] as List<TransactionModel>;
      _isLoading = false;
    });
  }

  List<TransactionModel> get _filteredInvestments {
    return _allInvestments
        .where((tx) {
          if (_selectedTypeId != null && tx.categoryId != _selectedTypeId) {
            return false;
          }
          if (_selectedDateFilter != null &&
              (tx.transactionDate.year != _selectedDateFilter!.year ||
                  tx.transactionDate.month != _selectedDateFilter!.month ||
                  tx.transactionDate.day != _selectedDateFilter!.day)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  int get _totalInvestedPaise {
    var total = 0;
    for (final tx in _filteredInvestments) {
      total += tx.amountPaise;
    }
    return total;
  }

  Future<void> _pickDateFilter() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateFilter ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDateFilter = picked;
      });
    }
  }

  Future<void> _openForm({TransactionModel? existing}) async {
    if (_types.isEmpty || _accounts.isEmpty) {
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => InvestmentFormSheet(
        investmentTypes: _types,
        accounts: _accounts,
        existing: existing,
        onSave: (tx) async {
          if (tx.id == null) {
            await widget.transactionRepository.create(tx);
          } else {
            await widget.transactionRepository.update(tx);
          }
        },
      ),
    );
    if (saved == true) {
      await _reloadData();
    }
  }

  Future<void> _confirmDelete(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Investment'),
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
    if (confirmed == true && tx.id != null) {
      await widget.transactionRepository.delete(tx.id!);
      await _reloadData();
    }
  }

  void _showDetails(TransactionModel tx) {
    final typeName = _typeName(tx.categoryId);

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tx.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    formatInr(tx.amountPaise),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.investment,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailRow(label: 'Type', value: typeName),
              _DetailRow(
                label: 'Date',
                value: DateFormatter.fullDate(tx.transactionDate),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _confirmDelete(tx);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _openForm(existing: tx);
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _typeName(int? categoryId) {
    if (categoryId == null) {
      return 'Investment';
    }
    for (final t in _types) {
      if (t.id == categoryId) {
        return t.name;
      }
    }
    return 'Investment';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = _filteredInvestments;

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
                  'Total Invested',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatInr(_totalInvestedPaise),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.investment,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Investment'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _selectedTypeId == null,
                onSelected: (_) {
                  setState(() {
                    _selectedTypeId = null;
                  });
                },
              ),
              const SizedBox(width: 8),
              ..._types.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.name),
                    selected: _selectedTypeId == type.id,
                    onSelected: (_) {
                      setState(() {
                        _selectedTypeId = _selectedTypeId == type.id
                            ? null
                            : type.id;
                      });
                    },
                  ),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                label: Text(
                  _selectedDateFilter == null
                      ? 'Date'
                      : DateFormatter.shortDate(_selectedDateFilter!),
                ),
                onPressed: _pickDateFilter,
              ),
              if (_selectedDateFilter != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Clear date filter',
                  onPressed: () {
                    setState(() {
                      _selectedDateFilter = null;
                    });
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    size: 32,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No investments recorded',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Add Investment" to record Mutual Funds, Stocks, Gold, or FDs.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: List.generate(items.length, (index) {
                final tx = items[index];
                final isLast = index == items.length - 1;
                final typeName = _typeName(tx.categoryId);

                return Column(
                  children: [
                    ListTile(
                      onTap: () => _showDetails(tx),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.investment.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.trending_up_rounded,
                          size: 18,
                          color: AppColors.investment,
                        ),
                      ),
                      title: Text(
                        tx.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '$typeName • ${DateFormatter.shortDate(tx.transactionDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatInr(tx.amountPaise),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.investment,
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
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

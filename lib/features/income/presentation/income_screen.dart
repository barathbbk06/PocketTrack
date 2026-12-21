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
import 'widgets/income_form_sheet.dart';

/// Income management screen backed by Drift SQLite persistence.
class IncomeScreen extends StatefulWidget {
  const IncomeScreen({
    super.key,
    required this.categoryRepository,
    required this.accountRepository,
    required this.transactionRepository,
  });

  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  bool _isLoading = true;
  List<CategoryModel> _sources = const [];
  List<AccountModel> _accounts = const [];
  List<TransactionModel> _allIncome = const [];

  late DateTime _selectedMonth;
  int? _selectedSourceId;
  DateTime? _selectedDateFilter;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    final seeder = DefaultDataSeeder(
      categoryRepository: widget.categoryRepository,
      accountRepository: widget.accountRepository,
    );
    await seeder.seedIncomeDefaultsIfEmpty();
    await _reloadData();
  }

  Future<void> _reloadData() async {
    final results = await Future.wait([
      widget.categoryRepository.getAll(type: CategoryType.income),
      widget.accountRepository.getAll(),
      widget.transactionRepository.getAll(type: TransactionType.income),
    ]);

    if (!mounted) {
      return;
    }

    setState(() {
      _sources = results[0] as List<CategoryModel>;
      _accounts = results[1] as List<AccountModel>;
      _allIncome = results[2] as List<TransactionModel>;
      _isLoading = false;
    });
  }

  List<TransactionModel> get _filteredIncome {
    return _allIncome
        .where((tx) {
          final matchesMonth =
              tx.transactionDate.year == _selectedMonth.year &&
              tx.transactionDate.month == _selectedMonth.month;
          if (!matchesMonth) {
            return false;
          }
          if (_selectedSourceId != null && tx.categoryId != _selectedSourceId) {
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

  int get _monthlyTotalPaise {
    var total = 0;
    for (final tx in _allIncome) {
      if (tx.transactionDate.year == _selectedMonth.year &&
          tx.transactionDate.month == _selectedMonth.month) {
        total += tx.amountPaise;
      }
    }
    return total;
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
      _selectedDateFilter = null;
    });
  }

  Future<void> _pickDateFilter() async {
    final initial = _selectedDateFilter ?? _selectedMonth;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
        _selectedDateFilter = picked;
      });
    }
  }

  Future<void> _openForm({TransactionModel? existing}) async {
    if (_sources.isEmpty || _accounts.isEmpty) {
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => IncomeFormSheet(
        sources: _sources,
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
        title: const Text('Delete Income'),
        content: Text(
          'Delete ${formatInr(tx.amountPaise)} from ${tx.sender ?? tx.title}?',
        ),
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
    final sourceName = _sourceName(tx.categoryId, fallback: tx.title);
    final accountName = _accountName(tx.accountId);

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
                      sourceName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    formatInr(tx.amountPaise, showPositiveSign: true),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.income,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailRow(label: 'Sender', value: tx.sender ?? '—'),
              _DetailRow(label: 'Account', value: accountName),
              _DetailRow(
                label: 'Date',
                value: _formatFullDate(tx.transactionDate),
              ),
              if (tx.note != null && tx.note!.isNotEmpty)
                _DetailRow(label: 'Notes', value: tx.note!),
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

  String _sourceName(int? categoryId, {required String fallback}) {
    if (categoryId == null) {
      return fallback;
    }
    for (final s in _sources) {
      if (s.id == categoryId) {
        return s.name;
      }
    }
    return fallback;
  }

  String _accountName(int accountId) {
    for (final a in _accounts) {
      if (a.id == accountId) {
        return a.name;
      }
    }
    return 'Account';
  }

  String _formatMonth(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatShortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]}';
  }

  String _formatFullDate(DateTime date) {
    return '${_formatShortDate(date)} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = _filteredIncome;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => _changeMonth(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: Text(
                        _formatMonth(_selectedMonth),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: () => _changeMonth(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Income Received',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatInr(_monthlyTotalPaise),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.income,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Income'),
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
                selected: _selectedSourceId == null,
                onSelected: (_) {
                  setState(() {
                    _selectedSourceId = null;
                  });
                },
              ),
              const SizedBox(width: 8),
              ..._sources.map(
                (source) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(source.name),
                    selected: _selectedSourceId == source.id,
                    onSelected: (_) {
                      setState(() {
                        _selectedSourceId = _selectedSourceId == source.id
                            ? null
                            : source.id;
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
                      : _formatShortDate(_selectedDateFilter!),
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
                    Icons.arrow_downward_rounded,
                    size: 32,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No income recorded',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Add Income" to record pocket money, scholarship, or other income.',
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
                final sourceName = _sourceName(
                  tx.categoryId,
                  fallback: tx.title,
                );
                final accountName = _accountName(tx.accountId);

                return Column(
                  children: [
                    ListTile(
                      onTap: () => _showDetails(tx),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.income.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 18,
                          color: AppColors.income,
                        ),
                      ),
                      title: Text(
                        sourceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${tx.sender ?? 'Unknown'} • $accountName • ${_formatShortDate(tx.transactionDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatInr(tx.amountPaise, showPositiveSign: true),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.income,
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

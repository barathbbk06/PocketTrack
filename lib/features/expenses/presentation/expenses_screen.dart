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
import 'widgets/expense_form_sheet.dart';

/// Expense management screen backed by Drift SQLite persistence.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({
    super.key,
    required this.categoryRepository,
    required this.accountRepository,
    required this.transactionRepository,
  });

  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  bool _isLoading = true;
  List<CategoryModel> _categories = const [];
  List<AccountModel> _accounts = const [];
  List<TransactionModel> _allExpenses = const [];

  late DateTime _selectedMonth;
  int? _selectedCategoryId;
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
    await seeder.seedExpenseDefaultsIfEmpty();
    await _reloadData();
  }

  Future<void> _reloadData() async {
    final results = await Future.wait([
      widget.categoryRepository.getAll(type: CategoryType.expense),
      widget.accountRepository.getAll(),
      widget.transactionRepository.getAll(type: TransactionType.expense),
    ]);

    if (!mounted) {
      return;
    }

    setState(() {
      _categories = results[0] as List<CategoryModel>;
      _accounts = results[1] as List<AccountModel>;
      _allExpenses = results[2] as List<TransactionModel>;
      _isLoading = false;
    });
  }

  List<TransactionModel> get _filteredExpenses {
    return _allExpenses
        .where((tx) {
          final matchesMonth =
              tx.transactionDate.year == _selectedMonth.year &&
              tx.transactionDate.month == _selectedMonth.month;
          if (!matchesMonth) {
            return false;
          }
          if (_selectedCategoryId != null &&
              tx.categoryId != _selectedCategoryId) {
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
    for (final tx in _allExpenses) {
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
    if (_categories.isEmpty || _accounts.isEmpty) {
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExpenseFormSheet(
        categories: _categories,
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
    final categoryName = _categoryName(tx.categoryId, fallback: tx.title);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Delete ${formatInr(tx.amountPaise)} for $categoryName?'),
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
    final categoryName = _categoryName(tx.categoryId, fallback: tx.title);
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
                      categoryName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    '-${formatInr(tx.amountPaise)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.expense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailRow(label: 'Account', value: accountName),
              _DetailRow(
                label: 'Date',
                value: DateFormatter.fullDate(tx.transactionDate),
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

  String _categoryName(int? categoryId, {required String fallback}) {
    if (categoryId == null) {
      return fallback;
    }
    for (final c in _categories) {
      if (c.id == categoryId) {
        return c.name;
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

  IconData _categoryIcon(String categoryName) {
    return switch (categoryName) {
      'Food' => Icons.restaurant_outlined,
      'Water' => Icons.water_drop_outlined,
      'Entertainment' => Icons.movie_outlined,
      'Rent' => Icons.home_outlined,
      'Transport' => Icons.directions_transit_outlined,
      'Shopping' => Icons.shopping_bag_outlined,
      'Education' => Icons.school_outlined,
      'Personal Care' => Icons.spa_outlined,
      _ => Icons.receipt_long_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = _filteredExpenses;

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
                        DateFormatter.monthYear(_selectedMonth),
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
                  'Total Expenses',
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
                        color: AppColors.expense,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Expense'),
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
                selected: _selectedCategoryId == null,
                onSelected: (_) {
                  setState(() {
                    _selectedCategoryId = null;
                  });
                },
              ),
              const SizedBox(width: 8),
              ..._categories.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.name),
                    selected: _selectedCategoryId == category.id,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategoryId = _selectedCategoryId == category.id
                            ? null
                            : category.id;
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
                    Icons.receipt_long_rounded,
                    size: 32,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No expenses recorded',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Add Expense" to record food, rent, transport, or other expenses.',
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
                final categoryName = _categoryName(
                  tx.categoryId,
                  fallback: tx.title,
                );
                final accountName = _accountName(tx.accountId);
                final subtitleParts = [
                  accountName,
                  DateFormatter.shortDate(tx.transactionDate),
                  if (tx.note != null && tx.note!.isNotEmpty) tx.note!,
                ];

                return Column(
                  children: [
                    ListTile(
                      onTap: () => _showDetails(tx),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.expense.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _categoryIcon(categoryName),
                          size: 18,
                          color: AppColors.expense,
                        ),
                      ),
                      title: Text(
                        categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        subtitleParts.join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        '-${formatInr(tx.amountPaise)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.expense,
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

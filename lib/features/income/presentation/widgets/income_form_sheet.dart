import 'package:material_ui/material_ui.dart';

import '../../../../core/database/models/account_model.dart';
import '../../../../core/database/models/category_model.dart';
import '../../../../core/database/models/transaction_model.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Modal sheet for adding or editing an income transaction.
class IncomeFormSheet extends StatefulWidget {
  const IncomeFormSheet({
    super.key,
    required this.sources,
    required this.accounts,
    required this.onSave,
    this.existing,
  });

  final List<CategoryModel> sources;
  final List<AccountModel> accounts;
  final Future<void> Function(TransactionModel transaction) onSave;
  final TransactionModel? existing;

  @override
  State<IncomeFormSheet> createState() => _IncomeFormSheetState();
}

class _IncomeFormSheetState extends State<IncomeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _senderController;
  late final TextEditingController _noteController;

  late int _selectedSourceId;
  late int _selectedAccountId;
  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing == null
          ? ''
          : _paiseToEditableString(existing.amountPaise),
    );
    _senderController = TextEditingController(text: existing?.sender ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');

    _selectedSourceId = existing?.categoryId ?? widget.sources.first.id!;
    _selectedAccountId = existing?.accountId ?? widget.accounts.first.id!;
    _selectedDate = existing?.transactionDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _senderController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _paiseToEditableString(int paise) {
    final rupees = paise ~/ 100;
    final rem = paise % 100;
    return rem == 0 ? '$rupees' : '$rupees.${rem.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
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
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final amountPaise = parseInrToPaise(_amountController.text);
    if (amountPaise == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final sourceName = widget.sources
        .firstWhere((s) => s.id == _selectedSourceId)
        .name;
    final sender = _senderController.text.trim();
    final note = _noteController.text.trim();

    final model = TransactionModel(
      id: widget.existing?.id,
      type: TransactionType.income,
      amountPaise: amountPaise,
      accountId: _selectedAccountId,
      categoryId: _selectedSourceId,
      title: sourceName,
      sender: sender,
      note: note.isEmpty ? null : note,
      transactionDate: _selectedDate,
      createdAt: widget.existing?.createdAt,
    );

    try {
      await widget.onSave(model);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'Edit Income' : 'Add Income',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount (₹)',
                    hintText: 'e.g. 5000',
                    prefixText: '₹ ',
                  ),
                  validator: (value) {
                    if (parseInrToPaise(value ?? '') == null) {
                      return 'Enter a valid amount greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedSourceId,
                  decoration: const InputDecoration(labelText: 'Income Source'),
                  items: widget.sources
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedSourceId = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _senderController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Sender',
                    hintText: 'e.g. Parents, College, Company',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Sender is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedAccountId,
                  decoration: const InputDecoration(
                    labelText: 'Payment Account',
                  ),
                  items: widget.accounts
                      .map(
                        (a) => DropdownMenuItem<int>(
                          value: a.id,
                          child: Text(a.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedAccountId = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(_formatDate(_selectedDate)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Add an optional note',
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSaving ? null : _submit,
                        child: Text(
                          _isSaving
                              ? 'Saving...'
                              : (isEditing ? 'Save Changes' : 'Save Income'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

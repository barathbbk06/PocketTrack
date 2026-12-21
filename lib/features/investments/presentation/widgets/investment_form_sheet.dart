import 'package:material_ui/material_ui.dart';

import '../../../../core/database/models/account_model.dart';
import '../../../../core/database/models/category_model.dart';
import '../../../../core/database/models/transaction_model.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';

/// Modal sheet for adding or editing an investment contribution.
class InvestmentFormSheet extends StatefulWidget {
  const InvestmentFormSheet({
    super.key,
    required this.investmentTypes,
    required this.accounts,
    required this.onSave,
    this.existing,
  });

  final List<CategoryModel> investmentTypes;
  final List<AccountModel> accounts;
  final Future<void> Function(TransactionModel transaction) onSave;
  final TransactionModel? existing;

  @override
  State<InvestmentFormSheet> createState() => _InvestmentFormSheetState();
}

class _InvestmentFormSheetState extends State<InvestmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;

  late int _selectedTypeId;
  late int _selectedAccountId;
  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing == null
          ? ''
          : _paiseToEditableString(existing.amountPaise),
    );
    _selectedTypeId = existing?.categoryId ?? widget.investmentTypes.first.id!;
    _selectedAccountId = existing?.accountId ?? widget.accounts.first.id!;
    _selectedDate = existing?.transactionDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _paiseToEditableString(int paise) {
    final rupees = paise ~/ 100;
    final rem = paise % 100;
    return rem == 0 ? '$rupees' : '$rupees.${rem.toString().padLeft(2, '0')}';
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

    final model = TransactionModel(
      id: widget.existing?.id,
      type: TransactionType.investment,
      amountPaise: amountPaise,
      accountId: _selectedAccountId,
      categoryId: _selectedTypeId,
      title: _nameController.text.trim(),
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
                  isEditing ? 'Edit Investment' : 'Add Investment',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Investment Name',
                    hintText: 'e.g. Nifty 50 Index Fund',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Investment name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedTypeId,
                  decoration: const InputDecoration(
                    labelText: 'Investment Type',
                  ),
                  items: widget.investmentTypes
                      .map(
                        (t) => DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(t.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedTypeId = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount Invested (₹)',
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
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Investment Date',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(DateFormatter.fullDate(_selectedDate)),
                  ),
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
                              : (isEditing
                                    ? 'Save Changes'
                                    : 'Save Investment'),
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

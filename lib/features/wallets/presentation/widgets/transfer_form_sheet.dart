import 'package:material_ui/material_ui.dart';

import '../../../../core/database/models/account_model.dart';
import '../../../../core/database/models/transaction_model.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';

/// Modal sheet for transferring funds between two active accounts.
class TransferFormSheet extends StatefulWidget {
  const TransferFormSheet({
    super.key,
    required this.accounts,
    required this.onSave,
  });

  final List<AccountModel> accounts;
  final Future<void> Function(TransactionModel transfer) onSave;

  @override
  State<TransferFormSheet> createState() => _TransferFormSheetState();
}

class _TransferFormSheetState extends State<TransferFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late int _fromAccountId;
  late int _toAccountId;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fromAccountId = widget.accounts.first.id!;
    _toAccountId = widget.accounts.length > 1
        ? widget.accounts[1].id!
        : widget.accounts.first.id!;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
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
    if (amountPaise == null || _fromAccountId == _toAccountId) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final fromName = widget.accounts
        .firstWhere((a) => a.id == _fromAccountId)
        .name;
    final toName = widget.accounts.firstWhere((a) => a.id == _toAccountId).name;
    final note = _noteController.text.trim();

    final transfer = TransactionModel(
      type: TransactionType.transfer,
      amountPaise: amountPaise,
      accountId: _fromAccountId,
      toAccountId: _toAccountId,
      title: '$fromName → $toName',
      note: note.isEmpty ? null : note,
      transactionDate: _selectedDate,
    );

    try {
      await widget.onSave(transfer);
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
                  'Transfer Money',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _fromAccountId,
                  decoration: const InputDecoration(labelText: 'From Account'),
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
                        _fromAccountId = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _toAccountId,
                  decoration: const InputDecoration(labelText: 'To Account'),
                  items: widget.accounts
                      .map(
                        (a) => DropdownMenuItem<int>(
                          value: a.id,
                          child: Text(a.name),
                        ),
                      )
                      .toList(growable: false),
                  validator: (value) {
                    if (value == null || value == _fromAccountId) {
                      return 'Select a different destination account';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _toAccountId = value;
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
                    labelText: 'Amount (₹)',
                    hintText: 'e.g. 1000',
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
                      labelText: 'Date',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(DateFormatter.fullDate(_selectedDate)),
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
                        child: Text(_isSaving ? 'Transferring...' : 'Transfer'),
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

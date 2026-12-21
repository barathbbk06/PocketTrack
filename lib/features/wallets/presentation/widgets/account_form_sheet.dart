import 'package:material_ui/material_ui.dart';

import '../../../../core/database/models/account_model.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Modal sheet for adding or editing a wallet/payment account.
class AccountFormSheet extends StatefulWidget {
  const AccountFormSheet({super.key, required this.onSave, this.existing});

  final Future<void> Function(AccountModel account) onSave;
  final AccountModel? existing;

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late AccountType _selectedType;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _balanceController = TextEditingController(
      text: existing == null
          ? '0'
          : _paiseToEditableString(existing.initialBalancePaise),
    );
    _selectedType = existing?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  String _paiseToEditableString(int paise) {
    final rupees = paise ~/ 100;
    final rem = paise % 100;
    return rem == 0 ? '$rupees' : '$rupees.${rem.toString().padLeft(2, '0')}';
  }

  String _typeLabel(AccountType type) {
    return switch (type) {
      AccountType.cash => 'Cash',
      AccountType.bank => 'Bank Account',
      AccountType.upi => 'UPI',
      AccountType.other => 'Other',
    };
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final balancePaise = parseInrToPaise(
      _balanceController.text,
      allowZero: true,
    );
    if (balancePaise == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final existing = widget.existing;
    final account = AccountModel(
      id: existing?.id,
      name: _nameController.text.trim(),
      type: _selectedType,
      initialBalancePaise: balancePaise,
      isArchived: existing?.isArchived ?? false,
      createdAt: existing?.createdAt,
    );

    try {
      await widget.onSave(account);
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
                  isEditing ? 'Edit Account' : 'Add Account',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Account Name',
                    hintText: 'e.g. HDFC Savings, Cash Wallet',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Account name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AccountType>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(labelText: 'Account Type'),
                  items: AccountType.values
                      .map(
                        (type) => DropdownMenuItem<AccountType>(
                          value: type,
                          child: Text(_typeLabel(type)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _balanceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Opening Balance (₹)',
                    hintText: '0',
                    prefixText: '₹ ',
                  ),
                  validator: (value) {
                    if (parseInrToPaise(value ?? '', allowZero: true) == null) {
                      return 'Enter a valid non-negative balance';
                    }
                    return null;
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
                              : (isEditing ? 'Save Changes' : 'Save Account'),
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

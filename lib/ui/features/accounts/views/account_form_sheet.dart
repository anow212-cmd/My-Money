import 'package:flutter/material.dart';

import '../../../domain/models/account.dart';
import '../../../domain/services/smart_classifier.dart';
import '../../core/theme/app_theme.dart';
import '../view_models/accounts_view_model.dart';

/// نافذة إضافة أو تعديل حساب أو محفظة مالية ورصيدها الافتتاحي.
class AccountFormSheet extends StatefulWidget {
  const AccountFormSheet({
    super.key,
    required this.viewModel,
    required this.currencySymbol,
    this.existingAccount,
  });

  final AccountsViewModel viewModel;
  final String currencySymbol;
  final Account? existingAccount;

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late AccountType _selectedType;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final acc = widget.existingAccount;
    _nameController = TextEditingController(text: acc?.name ?? '');
    _balanceController = TextEditingController(
      text: acc != null ? acc.openingBalance.toStringAsFixed(0) : '0',
    );
    _selectedType = acc?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك أدخل اسم الحساب')),
      );
      return;
    }

    final normalized =
        SmartClassifier.normalizeDigits(_balanceController.text.trim());
    final opening = double.tryParse(normalized.isEmpty ? '0' : normalized);
    if (opening == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل قيمة صحيحة للرصيد الافتتاحي')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      if (widget.existingAccount == null) {
        await widget.viewModel.createAccount(
          name: name,
          type: _selectedType,
          openingBalance: opening,
        );
      } else {
        await widget.viewModel.updateAccount(
          widget.existingAccount!.copyWith(
            name: name,
            type: _selectedType,
            openingBalance: opening,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existingAccount != null;

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppTheme.backgroundNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppTheme.tealBadge,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEditing ? 'تعديل الحساب' : 'إضافة حساب / محفظة جديدة',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الحساب (مثل: محفظة فودافون كاش أو CIB)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AccountType>(
                value: _selectedType,
                dropdownColor: AppTheme.cardNavy,
                decoration: const InputDecoration(
                  labelText: 'نوع الحساب',
                ),
                items: AccountType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.arabicName),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: 'الرصيد الافتتاحي',
                  suffixText: widget.currencySymbol,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة الحساب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

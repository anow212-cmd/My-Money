import 'package:flutter/material.dart';

import '../../../domain/services/smart_classifier.dart';
import '../../core/theme/app_theme.dart';
import '../view_models/accounts_view_model.dart';

/// نافذة التحويل بين الحسابات (مثل سحب ATM أو تحويل إنستاباي) بدون احتسابه كمصروف أو دخل.
class TransferSheet extends StatefulWidget {
  const TransferSheet({
    super.key,
    required this.viewModel,
    required this.currencySymbol,
  });

  final AccountsViewModel viewModel;
  final String currencySymbol;

  @override
  State<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<TransferSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _fromAccountId;
  String? _toAccountId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final accounts = widget.viewModel.balances;
    if (accounts.length >= 2) {
      _fromAccountId = accounts[0].account.id;
      _toAccountId = accounts[1].account.id;
    } else if (accounts.isNotEmpty) {
      _fromAccountId = accounts[0].account.id;
      _toAccountId = accounts[0].account.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_fromAccountId == null || _toAccountId == null) return;
    if (_fromAccountId == _toAccountId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر حسابين مختلفين لإتمام التحويل')),
      );
      return;
    }

    final normalized =
        SmartClassifier.normalizeDigits(_amountController.text.trim());
    final amount = double.tryParse(normalized);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغ تحويل صحيح')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.viewModel.createTransfer(
        fromAccountId: _fromAccountId!,
        toAccountId: _toAccountId!,
        amount: amount,
        date: DateTime.now(),
        note: _noteController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final balances = widget.viewModel.balances;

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
                    Icons.swap_horiz_rounded,
                    color: AppTheme.orangeBadge,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'تحويل بين الحسابات',
                      style: TextStyle(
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
              const Text(
                'يتم خصم المبلغ من الحساب المرسل وإضافته للمستقبل بدون احتسابه كمصروف أو دخل.',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _fromAccountId,
                dropdownColor: AppTheme.cardNavy,
                decoration: const InputDecoration(labelText: 'من حساب (المرسل)'),
                items: balances
                    .map(
                      (b) => DropdownMenuItem(
                        value: b.account.id,
                        child: Text(b.account.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _fromAccountId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _toAccountId,
                dropdownColor: AppTheme.cardNavy,
                decoration:
                    const InputDecoration(labelText: 'إلى حساب (المستقبل)'),
                items: balances
                    .map(
                      (b) => DropdownMenuItem(
                        value: b.account.id,
                        child: Text(b.account.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _toAccountId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'المبلغ المحوّل',
                  suffixText: widget.currencySymbol,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري، مثل: سحب ATM أو تحويل إنستاباي)',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.orangeBadge,
                  foregroundColor: AppTheme.backgroundNavy,
                ),
                onPressed: _saving || balances.length < 2 ? null : _submit,
                icon: const Icon(Icons.swap_horiz_rounded),
                label: const Text('تنفيذ التحويل'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

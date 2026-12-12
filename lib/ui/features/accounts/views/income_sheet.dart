import 'package:flutter/material.dart';

import '../../../domain/models/income_category.dart';
import '../../../domain/services/smart_classifier.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/category_outline_icons.dart';
import '../view_models/accounts_view_model.dart';

/// نافذة إضافة دخل (الفلوس الداخلة) وتوجيهه مباشرة لأحد الحسابات المسجلة.
class IncomeSheet extends StatefulWidget {
  const IncomeSheet({
    super.key,
    required this.viewModel,
    required this.currencySymbol,
    this.initialCategory = IncomeCategory.salary,
  });

  final AccountsViewModel viewModel;
  final String currencySymbol;
  final IncomeCategory initialCategory;

  @override
  State<IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<IncomeSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  late IncomeCategory _selectedCategory;
  String? _selectedAccountId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    if (widget.viewModel.balances.isNotEmpty) {
      _selectedAccountId = widget.viewModel.balances.first.account.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final normalized =
        SmartClassifier.normalizeDigits(_amountController.text.trim());
    final amount = double.tryParse(normalized);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغاً صحيحاً للدخل')),
      );
      return;
    }

    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف حساباً أولاً لتوجيه الدخل إليه')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.viewModel.addIncome(
        title: _titleController.text.trim().isEmpty
            ? _selectedCategory.arabicName
            : _titleController.text.trim(),
        amount: amount,
        date: DateTime.now(),
        accountId: _selectedAccountId!,
        category: _selectedCategory,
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
                    Icons.trending_up_rounded,
                    color: AppTheme.greenIncomeBadge,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'إضافة دخل (الفلوس الداخلة)',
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: IncomeCategory.values.map((cat) {
                  final selected = cat == _selectedCategory;
                  return ChoiceChip(
                    avatar: IncomeCategoryIcon(category: cat, size: 22),
                    label: Text(cat.arabicName),
                    selected: selected,
                    selectedColor: AppTheme.greenIncomeBadge,
                    backgroundColor: AppTheme.cardNavy,
                    labelStyle: TextStyle(
                      color: selected
                          ? AppTheme.backgroundNavy
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: widget.currencySymbol,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'الوصف (اختياري، الافتراضي: ${_selectedCategory.arabicName})',
                ),
              ),
              const SizedBox(height: 12),
              if (balances.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedAccountId,
                  dropdownColor: AppTheme.cardNavy,
                  decoration: const InputDecoration(
                    labelText: 'توجيه الدخل إلى حساب',
                  ),
                  items: balances
                      .map(
                        (b) => DropdownMenuItem(
                          value: b.account.id,
                          child: Text(b.account.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedAccountId = v),
                ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.greenIncomeBadge,
                  foregroundColor: AppTheme.backgroundNavy,
                ),
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('إضافة إلى الحساب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

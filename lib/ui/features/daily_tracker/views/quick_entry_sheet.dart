import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/account.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/services/smart_classifier.dart';
import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../../core/widgets/category_outline_icons.dart';
import '../../core/widgets/privacy_amount_text.dart';
import '../view_models/daily_tracker_view_model.dart';

/// نافذة الإدخال اليومي السريع: إضافة بنود متتالية مع تصنيف ذكي تلقائي وتعديل يدوي فوري.
class QuickEntrySheet extends StatefulWidget {
  const QuickEntrySheet({
    super.key,
    required this.viewModel,
    required this.appState,
  });

  final DailyTrackerViewModel viewModel;
  final AppStateViewModel appState;

  @override
  State<QuickEntrySheet> createState() => _QuickEntrySheetState();
}

class _QuickEntrySheetState extends State<QuickEntrySheet> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _itemFocusNode = FocusNode();

  ExpenseSubCategory _selectedSubCategory = ExpenseSubCategory.other;
  bool _manualOverride = false;
  bool _matchedAutomatically = false;
  String? _selectedAccountId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final accounts = widget.viewModel.accounts;
    if (accounts.isNotEmpty) {
      _selectedAccountId = accounts.first.id;
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _amountController.dispose();
    _itemFocusNode.dispose();
    super.dispose();
  }

  void _onTitleChanged(String text) {
    final parsed = SmartClassifier.parseQuickInput(text);
    setState(() {
      if (!_manualOverride) {
        _selectedSubCategory = parsed.subCategory;
        _matchedAutomatically = parsed.matchedAutomatically;
      }
      if (parsed.amount != null && _amountController.text.trim().isEmpty) {
        // عرض المبلغ المستخلص تلقائياً فقط إن أراد المستخدم ذلك عند الحفظ أو كاقتراح
      }
    });
  }

  Future<bool> _submitCurrentItem({bool silentIfEmpty = false}) async {
    var rawTitle = _itemController.text.trim();
    var rawAmount = SmartClassifier.normalizeDigits(_amountController.text.trim());

    if (rawTitle.isEmpty && rawAmount.isEmpty) {
      return silentIfEmpty;
    }

    final parsed = SmartClassifier.parseQuickInput(rawTitle);
    double? amount = double.tryParse(rawAmount);
    if (amount == null && parsed.amount != null) {
      amount = parsed.amount;
      rawTitle = parsed.title;
    }

    if (amount == null || amount <= 0) {
      if (!silentIfEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('أدخل مبلغاً صحيحاً للمصروف')),
        );
      }
      return false;
    }

    final finalTitle = rawTitle.isEmpty ? _selectedSubCategory.arabicName : rawTitle;
    final accountId = _selectedAccountId ??
        (widget.viewModel.accounts.isNotEmpty
            ? widget.viewModel.accounts.first.id
            : 'acc_cash');

    setState(() => _saving = true);
    try {
      await widget.viewModel.addExpense(
        title: finalTitle,
        amount: amount,
        accountId: accountId,
        subCategory: _selectedSubCategory,
      );
      _itemController.clear();
      _amountController.clear();
      setState(() {
        _manualOverride = false;
        _matchedAutomatically = false;
        _selectedSubCategory = ExpenseSubCategory.other;
      });
      _itemFocusNode.requestFocus();
      return true;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveAndGoToDashboard() async {
    final ok = await _submitCurrentItem(silentIfEmpty: true);
    if (!ok || !mounted) return;
    Navigator.of(context).pop();
    widget.appState.setTabIndex(1);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewModel, widget.appState]),
      builder: (context, _) {
        final dateLabel = DateFormat(
          'EEEE d MMMM yyyy',
          'ar',
        ).format(widget.viewModel.selectedDate);
        final accounts = widget.viewModel.accounts;
        final breakdown = widget.viewModel.daySectionBreakdown;
        final dayExpenses = widget.viewModel.dayExpenses;

        return Container(
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: const BoxDecoration(
            color: AppTheme.backgroundNavy,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.dividerCreamGreen.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.edit_calendar_outlined,
                        color: AppTheme.tealBadge,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'إدخال سريع لمصاريف اليوم',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              dateLabel,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // حقول الإدخال السريع (تقبل مثلاً "مواصلات 80" أو البند + المبلغ منفصلين)
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _itemController,
                          focusNode: _itemFocusNode,
                          autofocus: true,
                          textInputAction: TextInputAction.next,
                          onChanged: _onTitleChanged,
                          decoration: const InputDecoration(
                            labelText: 'البند (مثلاً: مواصلات 80 أو فطار)',
                            prefixIcon: Icon(Icons.receipt_long_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submitCurrentItem(),
                          decoration: InputDecoration(
                            labelText: 'المبلغ',
                            suffixText: widget.appState.currencySymbol,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // شريط التصنيف التلقائي الذكي + إمكانية التعديل اليدوي بضغطة
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.cardNavy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _selectedSubCategory.section.badgeColor
                            .withOpacity(0.55),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ExpenseSubCategoryIcon(
                              subCategory: _selectedSubCategory,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _manualOverride
                                    ? 'تصنيف يدوي: ${_selectedSubCategory.section.arabicName} • ${_selectedSubCategory.arabicName}'
                                    : _matchedAutomatically
                                        ? 'تصنيف تلقائي ذكي: ${_selectedSubCategory.section.arabicName} • ${_selectedSubCategory.arabicName}'
                                        : 'القسم: ${_selectedSubCategory.section.arabicName} • ${_selectedSubCategory.arabicName}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _selectedSubCategory.section.badgeColor,
                                ),
                              ),
                            ),
                            if (_manualOverride)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _manualOverride = false;
                                    _onTitleChanged(_itemController.text);
                                  });
                                },
                                child: const Text('تلقائي'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // أزرار الأقسام الأربعة
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ExpenseSection.values.map((section) {
                              final isSelected =
                                  _selectedSubCategory.section == section;
                              return Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: ChoiceChip(
                                  label: Text(section.arabicName),
                                  selected: isSelected,
                                  selectedColor: section.badgeColor,
                                  backgroundColor: AppTheme.cardNavyLight,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? AppTheme.backgroundNavy
                                        : AppTheme.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      _manualOverride = true;
                                      _selectedSubCategory =
                                          section.subCategories.first;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // البنود الفرعية للقسم المختار
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _selectedSubCategory.section.subCategories
                              .map((sub) {
                            final isSelected = sub == _selectedSubCategory;
                            return ChoiceChip(
                              label: Text(sub.arabicName),
                              selected: isSelected,
                              selectedColor: AppTheme.dividerCreamGreen,
                              backgroundColor: AppTheme.backgroundNavy,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppTheme.backgroundNavy
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _manualOverride = true;
                                  _selectedSubCategory = sub;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // اختيار الحساب المدفوع منه + زر الإضافة المتتالية
                  Row(
                    children: [
                      if (accounts.isNotEmpty)
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedAccountId ?? accounts.first.id,
                            decoration: const InputDecoration(
                              labelText: 'الحساب / المحفظة',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            dropdownColor: AppTheme.cardNavy,
                            items: accounts
                                .map(
                                  (Account acc) => DropdownMenuItem<String>(
                                    value: acc.id,
                                    child: Text(
                                      acc.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedAccountId = value);
                              }
                            },
                          ),
                        ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _saving ? null : () => _submitCurrentItem(),
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('إضافة بند'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ملخص اليوم الفوري
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.cardNavy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.dividerCreamGreen.withOpacity(0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ملخص اليوم الفوري',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            PrivacyAmountText(
                              amount: widget.viewModel.dayExpenseTotal,
                              appState: widget.appState,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppTheme.tealBadge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: ExpenseSection.values.map((section) {
                            final total = breakdown[section] ?? 0.0;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: section.badgeColor.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: section.badgeColor.withOpacity(0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${section.arabicName}: ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: section.badgeColor,
                                    ),
                                  ),
                                  PrivacyAmountText(
                                    amount: total,
                                    appState: widget.appState,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        if (dayExpenses.isNotEmpty) ...[
                          const Divider(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 150),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: dayExpenses.length,
                              itemBuilder: (context, index) {
                                final item = dayExpenses[index];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    children: [
                                      if (item.expenseSubCategory != null)
                                        ExpenseSubCategoryIcon(
                                          subCategory: item.expenseSubCategory!,
                                          size: 24,
                                        ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${item.title} (${item.expenseSubCategory?.arabicName ?? ''})',
                                          style: const TextStyle(fontSize: 13),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      PrivacyAmountText(
                                        amount: item.amount,
                                        appState: widget.appState,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => widget.viewModel
                                            .deleteTransaction(item.id),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.orangeBadge,
                        foregroundColor: AppTheme.backgroundNavy,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _saving ? null : _saveAndGoToDashboard,
                      icon: const Icon(Icons.dashboard_customize_outlined),
                      label: const Text(
                        'حفظ والانتقال للوحة التقسيمة الرئيسية',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

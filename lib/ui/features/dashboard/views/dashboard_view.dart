import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/models/transaction_record.dart';
import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../../core/widgets/category_outline_icons.dart';
import '../../core/widgets/privacy_amount_text.dart';
import '../../core/widgets/section_badge.dart';
import '../view_models/dashboard_view_model.dart';

/// الشاشة الرئيسية "اعرف فلوسك راحت فين" المطابقة لتصميم الصورة المرفقة بدقة.
class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    required this.viewModel,
    required this.appState,
  });

  final DashboardViewModel viewModel;
  final AppStateViewModel appState;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadData();
  }

  void _showCategoryDetails({
    required String title,
    required Color accentColor,
    required List<TransactionRecord> items,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.backgroundNavy,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 24,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تفاصيل: $title (${widget.viewModel.period.arabicLabel})',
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
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'لا توجد مصروفات مسجلة في هذا التصنيف خلال الفترة المحددة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final tx = items[index];
                        final dateStr =
                            DateFormat('d MMM yyyy', 'ar').format(tx.date);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.cardNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              if (tx.expenseSubCategory != null)
                                ExpenseSubCategoryIcon(
                                  subCategory: tx.expenseSubCategory!,
                                  size: 28,
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '$dateStr • ${tx.expenseSubCategory?.arabicName ?? ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PrivacyAmountText(
                                amount: tx.amount,
                                appState: widget.appState,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await widget.viewModel
                                      .deleteTransaction(tx.id);
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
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
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewModel, widget.appState]),
      builder: (context, _) {
        final sectionTotals = widget.viewModel.sectionTotals;
        final subTotals = widget.viewModel.subCategoryTotals;

        return RefreshIndicator(
          onRefresh: widget.viewModel.loadData,
          color: AppTheme.tealBadge,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // الهيدر العلوي بالتدرج الدافئ المطابق للصورة المرفقة
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: const BoxDecoration(
                    gradient: AppTheme.headerGradient,
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 4,
                        top: 8,
                        child: Icon(
                          Icons.auto_awesome,
                          size: 26,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'اعرف فلوسك',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.backgroundNavy,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                          const Text(
                            'راحت فين',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.backgroundNavy,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundNavy.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'إجمالي (${widget.viewModel.period.arabicLabel}): ',
                                  style: const TextStyle(
                                    color: AppTheme.dividerCreamGreen,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                PrivacyAmountText(
                                  amount: widget.viewModel.totalExpenses,
                                  appState: widget.appState,
                                  style: const TextStyle(
                                    color: AppTheme.orangeBadge,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // شريط الفلترة: اليوم / الأسبوع / الشهر
                Container(
                  color: AppTheme.backgroundNavy,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Row(
                    children: DashboardPeriod.values.map((p) {
                      final isSelected = widget.viewModel.period == p;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => widget.viewModel.setPeriod(p),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.tealBadge
                                    : AppTheme.cardNavy,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.tealBadge
                                      : AppTheme.dividerCreamGreen
                                          .withOpacity(0.2),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                p.arabicLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: isSelected
                                      ? AppTheme.backgroundNavy
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const _CreamGreenDivider(),

                // البطاقات الأربع الرئيسية بتصميم مطابق للصورة مع فواصل كريمي/أخضر فاتح
                for (var i = 0; i < ExpenseSection.values.length; i++) ...[
                  _SectionDashboardCard(
                    section: ExpenseSection.values[i],
                    sectionTotal:
                        sectionTotals[ExpenseSection.values[i]] ?? 0.0,
                    subTotals: subTotals,
                    appState: widget.appState,
                    onTapSection: () {
                      final sec = ExpenseSection.values[i];
                      _showCategoryDetails(
                        title: sec.arabicName,
                        accentColor: sec.badgeColor,
                        items: widget.viewModel.transactionsForSection(sec),
                      );
                    },
                    onTapSubCategory: (sub) {
                      _showCategoryDetails(
                        title: sub.arabicName,
                        accentColor: sub.section.badgeColor,
                        items: widget.viewModel.transactionsForSubCategory(sub),
                      );
                    },
                  ),
                  const _CreamGreenDivider(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CreamGreenDivider extends StatelessWidget {
  const _CreamGreenDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3.5,
      width: double.infinity,
      color: AppTheme.dividerCreamGreen,
    );
  }
}

class _SectionDashboardCard extends StatelessWidget {
  const _SectionDashboardCard({
    required this.section,
    required this.sectionTotal,
    required this.subTotals,
    required this.appState,
    required this.onTapSection,
    required this.onTapSubCategory,
  });

  final ExpenseSection section;
  final double sectionTotal;
  final Map<ExpenseSubCategory, double> subTotals;
  final AppStateViewModel appState;
  final VoidCallback onTapSection;
  final ValueChanged<ExpenseSubCategory> onTapSubCategory;

  @override
  Widget build(BuildContext context) {
    final subs = section.subCategories;

    return Container(
      color: AppTheme.cardNavy,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // شارة القسم الملونة + إجمالي القسم تحتها + الخط العمودي الفاصل
          InkWell(
            onTap: onTapSection,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SectionBadge(
                  label: section.arabicName,
                  color: section.badgeColor,
                  showVerticalBar: false,
                  width: 88,
                ),
                const SizedBox(height: 6),
                PrivacyAmountText(
                  amount: sectionTotal,
                  appState: appState,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: section.badgeColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 1.8,
            height: 76,
            decoration: BoxDecoration(
              color: section.badgeColor.withOpacity(0.75),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),

          // صف الأيقونات الخطية للبنود الفرعية
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: subs.map((sub) {
                final subAmount = subTotals[sub] ?? 0.0;
                return Expanded(
                  child: InkWell(
                    onTap: () => onTapSubCategory(sub),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExpenseSubCategoryIcon(
                            subCategory: sub,
                            size: subs.length > 3 ? 36 : 42,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            sub.arabicName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          PrivacyAmountText(
                            amount: subAmount,
                            appState: appState,
                            showCurrency: false,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: subAmount > 0
                                  ? section.badgeColor
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

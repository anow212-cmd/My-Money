import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/expense_category.dart';
import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../../core/widgets/category_outline_icons.dart';
import '../../core/widgets/privacy_amount_text.dart';
import '../view_models/daily_tracker_view_model.dart';
import 'quick_entry_sheet.dart';

/// الشاشة الافتتاحية: التقويم اليومي التفاعلي ومسار التتبع اليومي السريع.
class DailyTrackerView extends StatefulWidget {
  const DailyTrackerView({
    super.key,
    required this.viewModel,
    required this.appState,
  });

  final DailyTrackerViewModel viewModel;
  final AppStateViewModel appState;

  @override
  State<DailyTrackerView> createState() => _DailyTrackerViewState();
}

class _DailyTrackerViewState extends State<DailyTrackerView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadData();
    widget.appState.addListener(_checkPendingQuickEntry);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPendingQuickEntry();
    });
  }

  @override
  void dispose() {
    widget.appState.removeListener(_checkPendingQuickEntry);
    super.dispose();
  }

  void _checkPendingQuickEntry() {
    if (widget.appState.pendingOpenTodayEntry && mounted) {
      widget.appState.consumePendingTodayEntry();
      _openQuickEntry();
    }
  }

  void _openQuickEntry() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickEntrySheet(
        viewModel: widget.viewModel,
        appState: widget.appState,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewModel, widget.appState]),
      builder: (context, _) {
        final selectedDate = widget.viewModel.selectedDate;
        final today = DateTime.now();
        final monthLabel = DateFormat('MMMM yyyy', 'ar').format(selectedDate);
        final selectedDayLabel =
            DateFormat('EEEE، d MMMM', 'ar').format(selectedDate);
        final weekDays = widget.viewModel.visibleWeekDays;
        final dayExpenses = widget.viewModel.dayExpenses;
        final breakdown = widget.viewModel.daySectionBreakdown;

        return Column(
          children: [
            // شريط التقويم التفاعلي العلوي (تبديل الأسابيع والشهور + شريط الأيام)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.cardNavy,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.dividerCreamGreen.withOpacity(0.25),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'الشهر السابق',
                        onPressed: widget.viewModel.previousMonth,
                        icon: const Icon(Icons.keyboard_double_arrow_right),
                      ),
                      IconButton(
                        tooltip: 'الأسبوع السابق',
                        onPressed: widget.viewModel.previousWeek,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          monthLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.dividerCreamGreen,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'الأسبوع التالي',
                        onPressed: widget.viewModel.nextWeek,
                        icon: const Icon(Icons.chevron_right),
                      ),
                      IconButton(
                        tooltip: 'الشهر التالي',
                        onPressed: widget.viewModel.nextMonth,
                        icon: const Icon(Icons.keyboard_double_arrow_left),
                      ),
                      TextButton(
                        onPressed: widget.viewModel.goToToday,
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.tealBadge,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text(
                          'اليوم',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: weekDays.map((day) {
                      final isSelected = _isSameDay(day, selectedDate);
                      final isToday = _isSameDay(day, today);
                      final dayTotal = widget.viewModel.totalForDay(day);
                      final dayShortName = DateFormat('EEEE', 'ar').format(day);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            await widget.viewModel.selectDate(day);
                            if (mounted) _openQuickEntry();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.tealBadge
                                  : isToday
                                      ? AppTheme.cardNavyLight
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isToday && !isSelected
                                    ? AppTheme.orangeBadge
                                    : isSelected
                                        ? AppTheme.tealBadge
                                        : AppTheme.dividerCreamGreen
                                            .withOpacity(0.15),
                                width: isToday ? 1.6 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  dayShortName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppTheme.backgroundNavy
                                        : AppTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? AppTheme.backgroundNavy
                                        : AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: dayTotal > 0
                                        ? (isSelected
                                            ? AppTheme.backgroundNavy
                                            : AppTheme.orangeBadge)
                                        : Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // بطاقة ملخص اليوم الفوري + زر الإدخال السريع
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.cardNavy,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.dividerCreamGreen.withOpacity(0.22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedDayLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Text(
                                    'إجمالي مصاريف اليوم: ',
                                    style: TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  PrivacyAmountText(
                                    amount: widget.viewModel.dayExpenseTotal,
                                    appState: widget.appState,
                                    style: const TextStyle(
                                      color: AppTheme.tealBadge,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _openQuickEntry,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('إضافة سريعة'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: ExpenseSection.values.map((section) {
                        final value = breakdown[section] ?? 0.0;
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundNavy,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: section.badgeColor.withOpacity(0.45),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  section.arabicName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: section.badgeColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                PrivacyAmountText(
                                  amount: value,
                                  appState: widget.appState,
                                  showCurrency: false,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // قائمة بنود اليوم المسجلة
            Expanded(
              child: widget.viewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : dayExpenses.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 56,
                                  color: AppTheme.dividerCreamGreen
                                      .withOpacity(0.45),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'لم تسجل مصاريف لهذا اليوم بعد',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'اضغط على أي يوم في التقويم أو زر الإضافة السريعة لتسجيل بنودك مع التصنيف التلقائي.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: dayExpenses.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = dayExpenses[index];
                            final section = item.expenseSection ??
                                ExpenseSection.lifestyle;
                            final sub = item.expenseSubCategory ??
                                ExpenseSubCategory.other;

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cardNavy,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: section.badgeColor.withOpacity(0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ExpenseSubCategoryIcon(
                                    subCategory: sub,
                                    size: 36,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${section.arabicName} • ${sub.arabicName}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: section.badgeColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PrivacyAmountText(
                                    amount: item.amount,
                                    appState: widget.appState,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => widget.viewModel
                                        .deleteTransaction(item.id),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppTheme.textMuted,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            // زر الانتقال المباشر إلى لوحة التقسيمة الرئيسية
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.orangeBadge,
                    foregroundColor: AppTheme.backgroundNavy,
                  ),
                  onPressed: () => widget.appState.setTabIndex(1),
                  icon: const Icon(Icons.dashboard_outlined),
                  label: const Text('حفظ والانتقال للوحة التقسيمة الرئيسية'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

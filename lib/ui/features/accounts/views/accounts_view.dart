import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/account.dart';
import '../../../domain/models/income_category.dart';
import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../../core/widgets/category_outline_icons.dart';
import '../../core/widgets/privacy_amount_text.dart';
import '../../core/widgets/section_badge.dart';
import '../view_models/accounts_view_model.dart';
import 'account_form_sheet.dart';
import 'income_sheet.dart';
import 'transfer_sheet.dart';

/// تبويب الحسابات والمحافظ والتحويلات وقسم الدخل "الفلوس الداخلة".
class AccountsView extends StatefulWidget {
  const AccountsView({
    super.key,
    required this.viewModel,
    required this.appState,
  });

  final AccountsViewModel viewModel;
  final AppStateViewModel appState;

  @override
  State<AccountsView> createState() => _AccountsViewState();
}

class _AccountsViewState extends State<AccountsView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadData();
  }

  void _openAccountSheet([Account? existing]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AccountFormSheet(
        viewModel: widget.viewModel,
        currencySymbol: widget.appState.currencySymbol,
        existingAccount: existing,
      ),
    );
  }

  void _openTransferSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransferSheet(
        viewModel: widget.viewModel,
        currencySymbol: widget.appState.currencySymbol,
      ),
    );
  }

  void _openIncomeSheet([IncomeCategory initial = IncomeCategory.salary]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IncomeSheet(
        viewModel: widget.viewModel,
        currencySymbol: widget.appState.currencySymbol,
        initialCategory: initial,
      ),
    );
  }

  IconData _iconForAccountType(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return Icons.payments_outlined;
      case AccountType.bank:
        return Icons.account_balance_outlined;
      case AccountType.ewallet:
        return Icons.phone_android_outlined;
      case AccountType.certificate:
        return Icons.verified_outlined;
      case AccountType.other:
        return Icons.account_balance_wallet_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewModel, widget.appState]),
      builder: (context, _) {
        final balances = widget.viewModel.balances;
        final incomeByCategory = widget.viewModel.incomeByCategory;
        final transfers = widget.viewModel.transfers;
        final incomeRecords = widget.viewModel.incomeRecords;

        return RefreshIndicator(
          onRefresh: widget.viewModel.loadData,
          color: AppTheme.tealBadge,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // بطاقة إجمالي الأرصدة الصافية + أزرار العمليات السريعة
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavy,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppTheme.dividerCreamGreen.withOpacity(0.28),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'إجمالي رصيد الحسابات والمحافظ',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      PrivacyAmountText(
                        amount: widget.viewModel.totalNetBalance,
                        appState: widget.appState,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.tealBadge,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'اضغط على أي مبلغ لإخفائه أو إظهاره',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openAccountSheet(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.tealBadge,
                                side: const BorderSide(color: AppTheme.tealBadge),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.add_card_outlined, size: 18),
                              label: const Text(
                                'حساب جديد',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: balances.length >= 2
                                  ? _openTransferSheet
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.orangeBadge,
                                foregroundColor: AppTheme.backgroundNavy,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: const Icon(
                                Icons.swap_horiz_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'تحويل بين الحسابات',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // قائمة الحسابات والمحافظ المسجلة
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    'الحسابات والمحافظ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.dividerCreamGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ...balances.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cardNavy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.dividerCreamGreen.withOpacity(0.18),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.cardNavyLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.tealBadge.withOpacity(0.5),
                            ),
                          ),
                          child: Icon(
                            _iconForAccountType(item.account.type),
                            color: AppTheme.tealBadge,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.account.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                item.account.type.arabicName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            PrivacyAmountText(
                              amount: item.currentBalance,
                              appState: widget.appState,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: item.currentBalance >= 0
                                    ? AppTheme.textPrimary
                                    : AppTheme.dangerRed,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'افتتاحي: ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                PrivacyAmountText(
                                  amount: item.account.openingBalance,
                                  appState: widget.appState,
                                  showCurrency: false,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        PopupMenuButton<String>(
                          color: AppTheme.cardNavyLight,
                          onSelected: (value) async {
                            if (value == 'edit') {
                              _openAccountSheet(item.account);
                            } else if (value == 'delete') {
                              await widget.viewModel
                                  .deleteAccount(item.account.id);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('تعديل الاسم / الرصيد الافتتاحي'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('حذف الحساب'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 14),

                // قسم الدخل (الفلوس الداخلة) بشارة خضراء #10B981
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavy,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.greenIncomeBadge.withOpacity(0.55),
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SectionBadge(
                                label: 'الفلوس الداخلة',
                                color: AppTheme.greenIncomeBadge,
                                showVerticalBar: false,
                                width: 92,
                              ),
                              const SizedBox(height: 6),
                              PrivacyAmountText(
                                amount: widget.viewModel.totalIncome,
                                appState: widget.appState,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.greenIncomeBadge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1.8,
                            height: 76,
                            decoration: BoxDecoration(
                              color: AppTheme.greenIncomeBadge.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: IncomeCategory.values.map((cat) {
                                final total = incomeByCategory[cat] ?? 0.0;
                                return Expanded(
                                  child: InkWell(
                                    onTap: () => _openIncomeSheet(cat),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 2,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IncomeCategoryIcon(
                                            category: cat,
                                            size: 36,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            cat.arabicName,
                                            maxLines: 2,
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          PrivacyAmountText(
                                            amount: total,
                                            appState: widget.appState,
                                            showCurrency: false,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: total > 0
                                                  ? AppTheme.greenIncomeBadge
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
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.greenIncomeBadge,
                          foregroundColor: AppTheme.backgroundNavy,
                        ),
                        onPressed: () => _openIncomeSheet(),
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('إضافة دخل جديد وتوجيهه لحساب'),
                      ),
                    ],
                  ),
                ),

                if (transfers.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'سجل التحويلات بين الحسابات',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.orangeBadge,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...transfers.take(8).map((tr) {
                    final fromName =
                        widget.viewModel.accountNameById(tr.fromAccountId);
                    final toName =
                        widget.viewModel.accountNameById(tr.toAccountId);
                    final dateStr =
                        DateFormat('d MMM yyyy', 'ar').format(tr.date);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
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
                          const Icon(
                            Icons.swap_horiz_rounded,
                            color: AppTheme.orangeBadge,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$fromName ← $toName',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  tr.note != null
                                      ? '$dateStr • ${tr.note}'
                                      : dateStr,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PrivacyAmountText(
                            amount: tr.amount,
                            appState: widget.appState,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.orangeBadge,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                widget.viewModel.deleteTransfer(tr.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                if (incomeRecords.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'أحدث عمليات الدخل',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.greenIncomeBadge,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...incomeRecords.take(8).map((inc) {
                    final accName =
                        widget.viewModel.accountNameById(inc.accountId);
                    final dateStr =
                        DateFormat('d MMM yyyy', 'ar').format(inc.date);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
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
                          if (inc.incomeCategory != null)
                            IncomeCategoryIcon(
                              category: inc.incomeCategory!,
                              size: 30,
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  inc.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  '$dateStr • $accName',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PrivacyAmountText(
                            amount: inc.amount,
                            appState: widget.appState,
                            showSign: true,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.greenIncomeBadge,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                widget.viewModel.deleteIncome(inc.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

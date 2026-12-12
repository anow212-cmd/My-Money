import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../view_models/app_state_view_model.dart';

/// عنصر عرض المبالغ المالية مع دعم الخصوصية: الضغط عليه يخفي/يظهر جميع الأرقام فوراً كنجوم (*****).
class PrivacyAmountText extends StatelessWidget {
  const PrivacyAmountText({
    super.key,
    required this.amount,
    required this.appState,
    this.style,
    this.showCurrency = true,
    this.showSign = false,
    this.maskedText = '*****',
    this.textAlign,
  });

  final double amount;
  final AppStateViewModel appState;
  final TextStyle? style;
  final bool showCurrency;
  final bool showSign;
  final String maskedText;
  final TextAlign? textAlign;

  static String formatNumber(double value) {
    final isWhole = value.truncateToDouble() == value;
    final formatter = NumberFormat(isWhole ? '#,##0' : '#,##0.##', 'en_US');
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final hidden = appState.isPrivacyHidden;
        final String displayText;
        if (hidden) {
          displayText = maskedText;
        } else {
          final prefix = showSign && amount > 0 ? '+' : '';
          final formatted = formatNumber(amount);
          displayText = showCurrency
              ? '$prefix$formatted ${appState.currencySymbol}'
              : '$prefix$formatted';
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: appState.togglePrivacyMode,
          child: Semantics(
            label: hidden ? 'مبلغ مخفي، اضغط للإظهار' : 'اضغط لإخفاء المبالغ',
            button: true,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Text(
                displayText,
                key: ValueKey<String>(displayText),
                style: style,
                textAlign: textAlign,
              ),
            ),
          ),
        );
      },
    );
  }
}

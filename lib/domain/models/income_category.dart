import 'package:flutter/material.dart';

/// بنود الدخل (الفلوس الداخلة).
enum IncomeCategory {
  salary(id: 'salary', arabicName: 'مرتب'),
  certificateInterest(id: 'certificate_interest', arabicName: 'فوائد شهادة'),
  sideWork(id: 'side_work', arabicName: 'عمل إضافي'),
  otherIncome(id: 'other_income', arabicName: 'دخل آخر');

  const IncomeCategory({
    required this.id,
    required this.arabicName,
  });

  static const Color badgeColor = Color(0xFF10B981);

  final String id;
  final String arabicName;

  static IncomeCategory fromId(String id) {
    return IncomeCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => IncomeCategory.otherIncome,
    );
  }
}

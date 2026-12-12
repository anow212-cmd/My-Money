import 'package:flutter/material.dart';

/// الأقسام الرئيسية الأربعة للمصروفات في تطبيق My Money.
enum ExpenseSection {
  fixed(
    id: 'fixed',
    arabicName: 'الثابت',
    badgeColorValue: 0xFFF59E0B,
  ),
  essential(
    id: 'essential',
    arabicName: 'الأساسي',
    badgeColorValue: 0xFF2DD4BF,
  ),
  lifestyle(
    id: 'lifestyle',
    arabicName: 'الحياة',
    badgeColorValue: 0xFFF59E0B,
  ),
  savings(
    id: 'savings',
    arabicName: 'الادخار والعطاء',
    badgeColorValue: 0xFF2DD4BF,
  );

  const ExpenseSection({
    required this.id,
    required this.arabicName,
    required this.badgeColorValue,
  });

  final String id;
  final String arabicName;
  final int badgeColorValue;

  Color get badgeColor => Color(badgeColorValue);

  List<ExpenseSubCategory> get subCategories => ExpenseSubCategory.values
      .where((sub) => sub.section == this)
      .toList(growable: false);

  static ExpenseSection fromId(String id) {
    return ExpenseSection.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ExpenseSection.lifestyle,
    );
  }
}

/// البنود الفرعية داخل كل قسم من أقسام المصروفات.
enum ExpenseSubCategory {
  // الثابت
  rent(id: 'rent', arabicName: 'إيجار', section: ExpenseSection.fixed),
  bills(id: 'bills', arabicName: 'فواتير', section: ExpenseSection.fixed),
  subscriptions(
    id: 'subscriptions',
    arabicName: 'اشتراكات',
    section: ExpenseSection.fixed,
  ),

  // الأساسي
  food(id: 'food', arabicName: 'أكل', section: ExpenseSection.essential),
  transport(
    id: 'transport',
    arabicName: 'مواصلات',
    section: ExpenseSection.essential,
  ),
  health(id: 'health', arabicName: 'صحة', section: ExpenseSection.essential),

  // الحياة
  cafe(id: 'cafe', arabicName: 'كافيه', section: ExpenseSection.lifestyle),
  outings(
    id: 'outings',
    arabicName: 'خروجات',
    section: ExpenseSection.lifestyle,
  ),
  shopping(
    id: 'shopping',
    arabicName: 'تسوق',
    section: ExpenseSection.lifestyle,
  ),
  other(
    id: 'other',
    arabicName: 'ملاحظات/أخرى',
    section: ExpenseSection.lifestyle,
  ),

  // الادخار والعطاء
  saving(id: 'saving', arabicName: 'تحويش', section: ExpenseSection.savings),
  goals(id: 'goals', arabicName: 'أهداف', section: ExpenseSection.savings),
  safety(id: 'safety', arabicName: 'أمان', section: ExpenseSection.savings),
  charity(
    id: 'charity',
    arabicName: 'عشور وتبرعات',
    section: ExpenseSection.savings,
  );

  const ExpenseSubCategory({
    required this.id,
    required this.arabicName,
    required this.section,
  });

  final String id;
  final String arabicName;
  final ExpenseSection section;

  static ExpenseSubCategory fromId(String id) {
    return ExpenseSubCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ExpenseSubCategory.other,
    );
  }
}

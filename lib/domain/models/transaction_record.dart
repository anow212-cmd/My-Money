import 'expense_category.dart';
import 'income_category.dart';

/// نوع المعاملة: مصروف أو دخل.
enum TransactionKind {
  expense('expense'),
  income('income');

  const TransactionKind(this.id);
  final String id;

  static TransactionKind fromId(String id) {
    return TransactionKind.values.firstWhere(
      (e) => e.id == id,
      orElse: () => TransactionKind.expense,
    );
  }
}

/// سجل معاملة مالية (مصروف أو دخل) مرتبط بحساب وتاريخ.
class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.amount,
    required this.date,
    required this.accountId,
    this.expenseSection,
    this.expenseSubCategory,
    this.incomeCategory,
    this.note,
    required this.createdAt,
  });

  final String id;
  final TransactionKind kind;
  final String title;
  final double amount;
  final DateTime date;
  final String accountId;
  final ExpenseSection? expenseSection;
  final ExpenseSubCategory? expenseSubCategory;
  final IncomeCategory? incomeCategory;
  final String? note;
  final DateTime createdAt;

  bool get isExpense => kind == TransactionKind.expense;
  bool get isIncome => kind == TransactionKind.income;

  TransactionRecord copyWith({
    String? id,
    TransactionKind? kind,
    String? title,
    double? amount,
    DateTime? date,
    String? accountId,
    ExpenseSection? expenseSection,
    ExpenseSubCategory? expenseSubCategory,
    IncomeCategory? incomeCategory,
    String? note,
    DateTime? createdAt,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      expenseSection: expenseSection ?? this.expenseSection,
      expenseSubCategory: expenseSubCategory ?? this.expenseSubCategory,
      incomeCategory: incomeCategory ?? this.incomeCategory,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kind': kind.id,
      'title': title,
      'amount': amount,
      'date': _formatDateOnly(date),
      'account_id': accountId,
      'expense_section': expenseSection?.id,
      'expense_sub_category': expenseSubCategory?.id,
      'income_category': incomeCategory?.id,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    final kind = TransactionKind.fromId(map['kind'] as String);
    final rawSub = map['expense_sub_category'] as String?;
    final rawSection = map['expense_section'] as String?;
    final rawIncome = map['income_category'] as String?;

    final sub = rawSub != null ? ExpenseSubCategory.fromId(rawSub) : null;
    final section = rawSection != null
        ? ExpenseSection.fromId(rawSection)
        : sub?.section;

    return TransactionRecord(
      id: map['id'] as String,
      kind: kind,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      accountId: map['account_id'] as String,
      expenseSection: kind == TransactionKind.expense ? section : null,
      expenseSubCategory: kind == TransactionKind.expense ? sub : null,
      incomeCategory: kind == TransactionKind.income && rawIncome != null
          ? IncomeCategory.fromId(rawIncome)
          : null,
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static String _formatDateOnly(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

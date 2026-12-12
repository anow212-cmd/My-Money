/// أنواع الحسابات والمحافظ المالية.
enum AccountType {
  cash(id: 'cash', arabicName: 'كاش'),
  bank(id: 'bank', arabicName: 'حساب بنكي'),
  ewallet(id: 'ewallet', arabicName: 'محفظة إلكترونية / إنستاباي'),
  certificate(id: 'certificate', arabicName: 'شهادات ادخار'),
  other(id: 'other', arabicName: 'أخرى');

  const AccountType({
    required this.id,
    required this.arabicName,
  });

  final String id;
  final String arabicName;

  static AccountType fromId(String id) {
    return AccountType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AccountType.cash,
    );
  }
}

/// نموذج الحساب أو المحفظة المالية.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.createdAt,
  });

  final String id;
  final String name;
  final AccountType type;
  final double openingBalance;
  final DateTime createdAt;

  Account copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? openingBalance,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.id,
      'opening_balance': openingBalance,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.fromId(map['type'] as String),
      openingBalance: (map['opening_balance'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

/// عرض الرصيد الحالي المحسوب للحساب.
class AccountBalanceSummary {
  const AccountBalanceSummary({
    required this.account,
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
  });

  final Account account;
  final double currentBalance;
  final double totalIncome;
  final double totalExpense;
}

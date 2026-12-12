import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/account.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/backup_data.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/income_category.dart';
import '../../domain/models/transaction_record.dart';
import '../../domain/models/transfer_record.dart';
import '../services/database_service.dart';

/// فلتر الفترة الزمنية للوحة الرئيسية "اعرف فلوسك راحت فين".
enum DashboardPeriod {
  day('اليوم'),
  week('الأسبوع'),
  month('الشهر');

  const DashboardPeriod(this.arabicLabel);
  final String arabicLabel;
}

/// المستودع الرئيسي للبيانات المالية (مصدر الحقيقة الوحيد في التطبيق).
class MoneyRepository {
  MoneyRepository({required DatabaseService databaseService})
      : _dbService = databaseService;

  final DatabaseService _dbService;
  static const Uuid _uuid = Uuid();

  Future<List<Account>> getAccounts() async {
    final db = await _dbService.database;
    final rows = await db.query('accounts', orderBy: 'created_at ASC');
    return rows.map(Account.fromMap).toList();
  }

  Future<Account> createAccount({
    required String name,
    required AccountType type,
    required double openingBalance,
  }) async {
    final db = await _dbService.database;
    final account = Account(
      id: _uuid.v4(),
      name: name.trim(),
      type: type,
      openingBalance: openingBalance,
      createdAt: DateTime.now(),
    );
    await db.insert('accounts', account.toMap());
    return account;
  }

  Future<void> updateAccount(Account account) async {
    final db = await _dbService.database;
    await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteAccount(String accountId) async {
    final db = await _dbService.database;
    await db.delete(
      'accounts',
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  Future<List<TransactionRecord>> getAllTransactions() async {
    final db = await _dbService.database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionRecord.fromMap).toList();
  }

  Future<List<TransactionRecord>> getTransactionsByDateRange(
    DateTime start,
    DateTime end, {
    TransactionKind? kind,
  }) async {
    final db = await _dbService.database;
    final startStr = _formatDateOnly(start);
    final endStr = _formatDateOnly(end);

    final whereParts = <String>['date >= ?', 'date <= ?'];
    final args = <Object>[startStr, endStr];

    if (kind != null) {
      whereParts.add('kind = ?');
      args.add(kind.id);
    }

    final rows = await db.query(
      'transactions',
      where: whereParts.join(' AND '),
      whereArgs: args,
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionRecord.fromMap).toList();
  }

  Future<List<TransactionRecord>> getTransactionsForDay(DateTime day) {
    return getTransactionsByDateRange(day, day);
  }

  Future<TransactionRecord> addExpense({
    required String title,
    required double amount,
    required DateTime date,
    required String accountId,
    required ExpenseSubCategory subCategory,
    String? note,
  }) async {
    final db = await _dbService.database;
    final record = TransactionRecord(
      id: _uuid.v4(),
      kind: TransactionKind.expense,
      title: title.trim(),
      amount: amount,
      date: DateTime(date.year, date.month, date.day),
      accountId: accountId,
      expenseSection: subCategory.section,
      expenseSubCategory: subCategory,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: DateTime.now(),
    );
    await db.insert('transactions', record.toMap());
    return record;
  }

  Future<void> addExpensesBatch(List<TransactionRecord> records) async {
    if (records.isEmpty) return;
    final db = await _dbService.database;
    final batch = db.batch();
    for (final record in records) {
      batch.insert('transactions', record.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<TransactionRecord> addIncome({
    required String title,
    required double amount,
    required DateTime date,
    required String accountId,
    required IncomeCategory category,
    String? note,
  }) async {
    final db = await _dbService.database;
    final record = TransactionRecord(
      id: _uuid.v4(),
      kind: TransactionKind.income,
      title: title.trim().isEmpty ? category.arabicName : title.trim(),
      amount: amount,
      date: DateTime(date.year, date.month, date.day),
      accountId: accountId,
      incomeCategory: category,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: DateTime.now(),
    );
    await db.insert('transactions', record.toMap());
    return record;
  }

  Future<void> updateTransaction(TransactionRecord record) async {
    final db = await _dbService.database;
    await db.update(
      'transactions',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await _dbService.database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<TransferRecord>> getTransfers() async {
    final db = await _dbService.database;
    final rows = await db.query(
      'transfers',
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransferRecord.fromMap).toList();
  }

  Future<TransferRecord> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    if (fromAccountId == toAccountId) {
      throw ArgumentError('لا يمكن التحويل إلى نفس الحساب');
    }
    if (amount <= 0) {
      throw ArgumentError('يجب أن يكون مبلغ التحويل أكبر من صفر');
    }

    final db = await _dbService.database;
    final transfer = TransferRecord(
      id: _uuid.v4(),
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      date: DateTime(date.year, date.month, date.day),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      createdAt: DateTime.now(),
    );
    await db.insert('transfers', transfer.toMap());
    return transfer;
  }

  Future<void> deleteTransfer(String id) async {
    final db = await _dbService.database;
    await db.delete(
      'transfers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// حساب الأرصدة الفعلية لجميع الحسابات (الرصيد الافتتاحي + الدخل - المصاريف + التحويلات الواردة - التحويلات الصادرة).
  Future<List<AccountBalanceSummary>> getAccountBalances() async {
    final accounts = await getAccounts();
    final transactions = await getAllTransactions();
    final transfers = await getTransfers();

    final incomeMap = <String, double>{};
    final expenseMap = <String, double>{};
    final transferInMap = <String, double>{};
    final transferOutMap = <String, double>{};

    for (final tx in transactions) {
      if (tx.isIncome) {
        incomeMap[tx.accountId] = (incomeMap[tx.accountId] ?? 0) + tx.amount;
      } else {
        expenseMap[tx.accountId] = (expenseMap[tx.accountId] ?? 0) + tx.amount;
      }
    }

    for (final tr in transfers) {
      transferOutMap[tr.fromAccountId] =
          (transferOutMap[tr.fromAccountId] ?? 0) + tr.amount;
      transferInMap[tr.toAccountId] =
          (transferInMap[tr.toAccountId] ?? 0) + tr.amount;
    }

    return accounts.map((acc) {
      final inc = incomeMap[acc.id] ?? 0;
      final exp = expenseMap[acc.id] ?? 0;
      final tIn = transferInMap[acc.id] ?? 0;
      final tOut = transferOutMap[acc.id] ?? 0;
      final current = acc.openingBalance + inc - exp + tIn - tOut;

      return AccountBalanceSummary(
        account: acc,
        currentBalance: current,
        totalIncome: inc,
        totalExpense: exp,
      );
    }).toList();
  }

  /// إجمالي مصاريف كل يوم في نطاق زمني لعرض النقاط والمؤشرات على شريط التقويم.
  Future<Map<String, double>> getDailyExpenseTotals(
    DateTime start,
    DateTime end,
  ) async {
    final txs = await getTransactionsByDateRange(
      start,
      end,
      kind: TransactionKind.expense,
    );
    final result = <String, double>{};
    for (final tx in txs) {
      final key = _formatDateOnly(tx.date);
      result[key] = (result[key] ?? 0) + tx.amount;
    }
    return result;
  }

  /// إنشاء حزمة النسخة الاحتياطية الكاملة.
  Future<BackupData> createBackupData(AppSettings settings) async {
    final accounts = await getAccounts();
    final transactions = await getAllTransactions();
    final transfers = await getTransfers();
    return BackupData(
      version: 1,
      exportedAt: DateTime.now(),
      accounts: accounts,
      transactions: transactions,
      transfers: transfers,
      settings: settings,
    );
  }

  /// استعادة نسخة احتياطية كاملة داخل Transaction ذرية.
  Future<void> restoreBackupData(BackupData backup) async {
    final db = await _dbService.database;
    await db.transaction((txn) async {
      await txn.delete('transfers');
      await txn.delete('transactions');
      await txn.delete('accounts');

      for (final account in backup.accounts) {
        await txn.insert(
          'accounts',
          account.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final tx in backup.transactions) {
        await txn.insert(
          'transactions',
          tx.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final tr in backup.transfers) {
        await txn.insert(
          'transfers',
          tr.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  static String formatDateKey(DateTime d) => _formatDateOnly(d);

  static String _formatDateOnly(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

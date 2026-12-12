import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// خدمة قاعدة البيانات المحلية (SQLite) للعمل بدون إنترنت.
class DatabaseService {
  DatabaseService({Database? customDatabase}) : _customDatabase = customDatabase;

  static const String _dbName = 'my_money.db';
  static const int _dbVersion = 1;

  Database? _customDatabase;
  Database? _db;

  Future<Database> get database async {
    if (_customDatabase != null) return _customDatabase!;
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: createSchema,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// إنشاء الجداول وبذر الحسابات الافتراضية لأول مرة.
  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        opening_balance REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        kind TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        account_id TEXT NOT NULL,
        expense_section TEXT,
        expense_sub_category TEXT,
        income_category TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (account_id) REFERENCES accounts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transfers (
        id TEXT PRIMARY KEY,
        from_account_id TEXT NOT NULL,
        to_account_id TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (from_account_id) REFERENCES accounts (id) ON DELETE CASCADE,
        FOREIGN KEY (to_account_id) REFERENCES accounts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_date ON transactions(date)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_kind ON transactions(kind)',
    );
    await db.execute(
      'CREATE INDEX idx_transfers_date ON transfers(date)',
    );

    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    batch.insert('accounts', {
      'id': 'acc_cash',
      'name': 'كاش (المحفظة)',
      'type': 'cash',
      'opening_balance': 0.0,
      'created_at': now,
    });
    batch.insert('accounts', {
      'id': 'acc_bank',
      'name': 'حساب بنكي',
      'type': 'bank',
      'opening_balance': 0.0,
      'created_at': now,
    });
    batch.insert('accounts', {
      'id': 'acc_instapay',
      'name': 'إنستاباي / محفظة إلكترونية',
      'type': 'ewallet',
      'opening_balance': 0.0,
      'created_at': now,
    });
    batch.insert('accounts', {
      'id': 'acc_cert',
      'name': 'شهادات ادخار',
      'type': 'certificate',
      'opening_balance': 0.0,
      'created_at': now,
    });
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}

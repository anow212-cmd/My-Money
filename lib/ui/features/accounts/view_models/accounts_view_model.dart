import 'package:flutter/foundation.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../domain/models/account.dart';
import '../../../domain/models/income_category.dart';
import '../../../domain/models/transaction_record.dart';
import '../../../domain/models/transfer_record.dart';
import '../../core/view_models/app_state_view_model.dart';

/// إدارة حالة شاشة الحسابات والمحافظ والتحويلات والدخل.
class AccountsViewModel extends ChangeNotifier {
  AccountsViewModel({
    required MoneyRepository repository,
    required AppStateViewModel appState,
  })  : _repository = repository,
        _appState = appState {
    _appState.addListener(_onAppStateChanged);
    _lastRevision = _appState.dataRevision;
  }

  final MoneyRepository _repository;
  final AppStateViewModel _appState;

  int _lastRevision = 0;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<AccountBalanceSummary> _balances = [];
  List<AccountBalanceSummary> get balances => _balances;

  List<TransactionRecord> _incomeRecords = [];
  List<TransactionRecord> get incomeRecords => _incomeRecords;

  List<TransferRecord> _transfers = [];
  List<TransferRecord> get transfers => _transfers;

  double get totalNetBalance =>
      _balances.fold(0.0, (sum, item) => sum + item.currentBalance);

  double get totalIncome =>
      _incomeRecords.fold(0.0, (sum, item) => sum + item.amount);

  Map<IncomeCategory, double> get incomeByCategory {
    final map = {for (final c in IncomeCategory.values) c: 0.0};
    for (final rec in _incomeRecords) {
      final cat = rec.incomeCategory;
      if (cat != null) {
        map[cat] = (map[cat] ?? 0) + rec.amount;
      }
    }
    return map;
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      _balances = await _repository.getAccountBalances();
      final allTx = await _repository.getAllTransactions();
      _incomeRecords =
          allTx.where((t) => t.isIncome).toList(growable: false);
      _transfers = await _repository.getTransfers();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createAccount({
    required String name,
    required AccountType type,
    required double openingBalance,
  }) async {
    await _repository.createAccount(
      name: name,
      type: type,
      openingBalance: openingBalance,
    );
    _appState.notifyDataChanged();
  }

  Future<void> updateAccount(Account account) async {
    await _repository.updateAccount(account);
    _appState.notifyDataChanged();
  }

  Future<void> deleteAccount(String id) async {
    await _repository.deleteAccount(id);
    _appState.notifyDataChanged();
  }

  Future<void> addIncome({
    required String title,
    required double amount,
    required DateTime date,
    required String accountId,
    required IncomeCategory category,
    String? note,
  }) async {
    await _repository.addIncome(
      title: title,
      amount: amount,
      date: date,
      accountId: accountId,
      category: category,
      note: note,
    );
    _appState.notifyDataChanged();
  }

  Future<void> deleteIncome(String id) async {
    await _repository.deleteTransaction(id);
    _appState.notifyDataChanged();
  }

  Future<void> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    await _repository.createTransfer(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      date: date,
      note: note,
    );
    _appState.notifyDataChanged();
  }

  Future<void> deleteTransfer(String id) async {
    await _repository.deleteTransfer(id);
    _appState.notifyDataChanged();
  }

  String accountNameById(String id) {
    for (final item in _balances) {
      if (item.account.id == id) return item.account.name;
    }
    return 'حساب';
  }

  void _onAppStateChanged() {
    if (_appState.dataRevision != _lastRevision) {
      _lastRevision = _appState.dataRevision;
      loadData();
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    super.dispose();
  }
}

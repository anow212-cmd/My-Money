import 'package:flutter/foundation.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/models/transaction_record.dart';
import '../../core/view_models/app_state_view_model.dart';

/// إدارة حالة الشاشة الرئيسية "اعرف فلوسك راحت فين" مع الفلترة الزمنية.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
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
  DashboardPeriod _period = DashboardPeriod.month;
  DashboardPeriod get period => _period;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<TransactionRecord> _expenses = [];
  List<TransactionRecord> get expenses => _expenses;

  double get totalExpenses =>
      _expenses.fold(0.0, (sum, tx) => sum + tx.amount);

  Map<ExpenseSection, double> get sectionTotals {
    final map = {for (final s in ExpenseSection.values) s: 0.0};
    for (final tx in _expenses) {
      final sec = tx.expenseSection;
      if (sec != null) {
        map[sec] = (map[sec] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  Map<ExpenseSubCategory, double> get subCategoryTotals {
    final map = {for (final sub in ExpenseSubCategory.values) sub: 0.0};
    for (final tx in _expenses) {
      final sub = tx.expenseSubCategory;
      if (sub != null) {
        map[sub] = (map[sub] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  List<TransactionRecord> transactionsForSubCategory(ExpenseSubCategory sub) {
    return _expenses
        .where((tx) => tx.expenseSubCategory == sub)
        .toList(growable: false);
  }

  List<TransactionRecord> transactionsForSection(ExpenseSection section) {
    return _expenses
        .where((tx) => tx.expenseSection == section)
        .toList(growable: false);
  }

  Future<void> setPeriod(DashboardPeriod period) async {
    if (_period == period) return;
    _period = period;
    await loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final range = _dateRangeForPeriod(_period, _appState.focusedDay);
      _expenses = await _repository.getTransactionsByDateRange(
        range.$1,
        range.$2,
        kind: TransactionKind.expense,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    _appState.notifyDataChanged();
  }

  static (DateTime, DateTime) _dateRangeForPeriod(
    DashboardPeriod period,
    DateTime reference,
  ) {
    final cleanRef = DateTime(reference.year, reference.month, reference.day);
    switch (period) {
      case DashboardPeriod.day:
        return (cleanRef, cleanRef);
      case DashboardPeriod.week:
        final offsetFromSaturday =
            (cleanRef.weekday - DateTime.saturday) % 7;
        final start = cleanRef.subtract(Duration(days: offsetFromSaturday));
        final end = start.add(const Duration(days: 6));
        return (start, end);
      case DashboardPeriod.month:
        final start = DateTime(cleanRef.year, cleanRef.month, 1);
        final end = DateTime(cleanRef.year, cleanRef.month + 1, 0);
        return (start, end);
    }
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

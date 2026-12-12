import 'package:flutter/foundation.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../domain/models/account.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/models/transaction_record.dart';
import '../../core/view_models/app_state_view_model.dart';

/// إدارة حالة شاشة التقويم والتتبع اليومي للمصاريف.
class DailyTrackerViewModel extends ChangeNotifier {
  DailyTrackerViewModel({
    required MoneyRepository repository,
    required AppStateViewModel appState,
  })  : _repository = repository,
        _appState = appState {
    _appState.addListener(_onAppStateChanged);
    _lastRevision = _appState.dataRevision;
    _selectedDate = _appState.focusedDay;
    _weekStart = _startOfArabicWeek(_selectedDate);
  }

  final MoneyRepository _repository;
  final AppStateViewModel _appState;

  int _lastRevision = 0;
  late DateTime _selectedDate;
  late DateTime _weekStart;

  DateTime get selectedDate => _selectedDate;
  DateTime get weekStart => _weekStart;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Account> _accounts = [];
  List<Account> get accounts => _accounts;

  List<TransactionRecord> _dayTransactions = [];
  List<TransactionRecord> get dayTransactions => _dayTransactions;

  Map<String, double> _weekDailyTotals = {};
  Map<String, double> get weekDailyTotals => _weekDailyTotals;

  List<TransactionRecord> get dayExpenses =>
      _dayTransactions.where((t) => t.isExpense).toList(growable: false);

  double get dayExpenseTotal =>
      dayExpenses.fold(0.0, (sum, item) => sum + item.amount);

  Map<ExpenseSection, double> get daySectionBreakdown {
    final map = <ExpenseSection, double>{
      for (final section in ExpenseSection.values) section: 0.0,
    };
    for (final tx in dayExpenses) {
      final sec = tx.expenseSection;
      if (sec != null) {
        map[sec] = (map[sec] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  List<DateTime> get visibleWeekDays => List.generate(
        7,
        (index) => _weekStart.add(Duration(days: index)),
      );

  /// بداية الأسبوع العربي من يوم السبت.
  static DateTime _startOfArabicWeek(DateTime date) {
    final clean = DateTime(date.year, date.month, date.day);
    // DateTime.saturday == 6, sunday == 7, monday == 1 .. friday == 5
    final offsetFromSaturday = (clean.weekday - DateTime.saturday) % 7;
    return clean.subtract(Duration(days: offsetFromSaturday));
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      _accounts = await _repository.getAccounts();
      _dayTransactions = await _repository.getTransactionsForDay(_selectedDate);
      final weekEnd = _weekStart.add(const Duration(days: 6));
      _weekDailyTotals = await _repository.getDailyExpenseTotals(
        _weekStart,
        weekEnd,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectDate(DateTime date) async {
    final clean = DateTime(date.year, date.month, date.day);
    _selectedDate = clean;
    _weekStart = _startOfArabicWeek(clean);
    _appState.setFocusedDay(clean);
    await loadData();
  }

  Future<void> goToToday() => selectDate(DateTime.now());

  Future<void> previousWeek() async {
    _weekStart = _weekStart.subtract(const Duration(days: 7));
    _selectedDate = _weekStart;
    _appState.setFocusedDay(_selectedDate);
    await loadData();
  }

  Future<void> nextWeek() async {
    _weekStart = _weekStart.add(const Duration(days: 7));
    _selectedDate = _weekStart;
    _appState.setFocusedDay(_selectedDate);
    await loadData();
  }

  Future<void> previousMonth() async {
    final target = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
    await selectDate(target);
  }

  Future<void> nextMonth() async {
    final target = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
    await selectDate(target);
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String accountId,
    required ExpenseSubCategory subCategory,
    String? note,
  }) async {
    await _repository.addExpense(
      title: title,
      amount: amount,
      date: _selectedDate,
      accountId: accountId,
      subCategory: subCategory,
      note: note,
    );
    _appState.notifyDataChanged();
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    _appState.notifyDataChanged();
  }

  double totalForDay(DateTime day) {
    final key = MoneyRepository.formatDateKey(day);
    return _weekDailyTotals[key] ?? 0.0;
  }

  void _onAppStateChanged() {
    if (_appState.dataRevision != _lastRevision) {
      _lastRevision = _appState.dataRevision;
      loadData();
    } else if (_appState.focusedDay != _selectedDate) {
      _selectedDate = _appState.focusedDay;
      _weekStart = _startOfArabicWeek(_selectedDate);
      loadData();
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    super.dispose();
  }
}

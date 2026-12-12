import 'package:flutter/foundation.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../data/services/preferences_service.dart';
import '../../../domain/models/app_settings.dart';

/// حالة التطبيق العامة المشتركة: وضع الخصوصية، التبويب النشط، الإعدادات، وإعادة التحميل.
class AppStateViewModel extends ChangeNotifier {
  AppStateViewModel({
    required PreferencesService preferencesService,
    required MoneyRepository repository,
  })  : _preferencesService = preferencesService,
        _repository = repository;

  final PreferencesService _preferencesService;
  final MoneyRepository _repository;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  bool get isPrivacyHidden => _settings.privacyMode;
  String get currencySymbol => _settings.currencySymbol;

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  int _dataRevision = 0;
  int get dataRevision => _dataRevision;

  DateTime _focusedDay = _stripTime(DateTime.now());
  DateTime get focusedDay => _focusedDay;

  bool _pendingOpenTodayEntry = false;
  bool get pendingOpenTodayEntry => _pendingOpenTodayEntry;

  Future<void> loadSettings() async {
    _settings = await _preferencesService.loadSettings();
    notifyListeners();
  }

  /// تبديل وضع الخصوصية وإخفاء/إظهار جميع الأرقام (مثل Thndr).
  Future<void> togglePrivacyMode() async {
    _settings = _settings.copyWith(privacyMode: !_settings.privacyMode);
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setFocusedDay(DateTime day) {
    _focusedDay = _stripTime(day);
    notifyListeners();
  }

  /// الانتقال المباشر إلى شاشة تسجيل مصاريف اليوم الحالي (عند الضغط على الإشعار).
  void navigateToTodayEntry() {
    _focusedDay = _stripTime(DateTime.now());
    _currentTabIndex = 0;
    _pendingOpenTodayEntry = true;
    notifyListeners();
  }

  void consumePendingTodayEntry() {
    _pendingOpenTodayEntry = false;
  }

  /// إعلام جميع الشاشات بتحديث البيانات في قاعدة البيانات.
  void notifyDataChanged() {
    _dataRevision++;
    notifyListeners();
  }

  MoneyRepository get repository => _repository;

  static DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);
}

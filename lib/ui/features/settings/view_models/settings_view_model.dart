import 'package:flutter/material.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../data/services/backup_service.dart';
import '../../../data/services/notification_service.dart';
import '../../core/view_models/app_state_view_model.dart';

/// إدارة حالة شاشة الإعدادات والإشعارات اليومية والنسخ الاحتياطي.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required AppStateViewModel appState,
    required MoneyRepository repository,
    required NotificationService notificationService,
    required BackupService backupService,
  })  : _appState = appState,
        _repository = repository,
        _notificationService = notificationService,
        _backupService = backupService;

  final AppStateViewModel _appState;
  final MoneyRepository _repository;
  final NotificationService _notificationService;
  final BackupService _backupService;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  Future<void> setReminderEnabled(bool enabled) async {
    final updated = _appState.settings.copyWith(dailyReminderEnabled: enabled);
    await _appState.updateSettings(updated);
    await _notificationService.scheduleDailyReminder(
      hour: updated.reminderHour,
      minute: updated.reminderMinute,
      enabled: enabled,
    );
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final updated = _appState.settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    await _appState.updateSettings(updated);
    await _notificationService.scheduleDailyReminder(
      hour: time.hour,
      minute: time.minute,
      enabled: updated.dailyReminderEnabled,
    );
  }

  Future<void> setCurrency(String currency) async {
    final updated = _appState.settings.copyWith(currencySymbol: currency);
    await _appState.updateSettings(updated);
  }

  Future<void> sendTestNotification() {
    return _notificationService.showTestNotification();
  }

  Future<String> exportJsonBackup() async {
    _isBusy = true;
    notifyListeners();
    try {
      final backup = await _repository.createBackupData(_appState.settings);
      return await _backupService.exportAndShareJson(backup);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String> exportCsvReport() async {
    _isBusy = true;
    notifyListeners();
    try {
      final accounts = await _repository.getAccounts();
      final txs = await _repository.getAllTransactions();
      final transfers = await _repository.getTransfers();
      return await _backupService.exportAndShareCsv(
        accounts: accounts,
        transactions: txs,
        transfers: transfers,
      );
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> importJsonBackup() async {
    _isBusy = true;
    notifyListeners();
    try {
      final backup = await _backupService.pickAndReadJsonBackup();
      if (backup == null) return false;
      await _repository.restoreBackupData(backup);
      if (backup.settings != null) {
        await _appState.updateSettings(backup.settings!);
      }
      _appState.notifyDataChanged();
      return true;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}

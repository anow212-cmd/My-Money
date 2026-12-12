import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'data/repositories/money_repository.dart';
import 'data/services/backup_service.dart';
import 'data/services/database_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/preferences_service.dart';
import 'ui/core/view_models/app_state_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');

  final databaseService = DatabaseService();
  final preferencesService = PreferencesService();
  final notificationService = NotificationService();
  final backupService = BackupService();
  final repository = MoneyRepository(databaseService: databaseService);

  final appState = AppStateViewModel(
    preferencesService: preferencesService,
    repository: repository,
  );
  await appState.loadSettings();

  await notificationService.initialize();
  await notificationService.scheduleDailyReminder(
    hour: appState.settings.reminderHour,
    minute: appState.settings.reminderMinute,
    enabled: appState.settings.dailyReminderEnabled,
  );

  runApp(
    MyMoneyApp(
      appState: appState,
      repository: repository,
      notificationService: notificationService,
      backupService: backupService,
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/repositories/money_repository.dart';
import 'data/services/backup_service.dart';
import 'data/services/notification_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/core/view_models/app_state_view_model.dart';
import 'ui/features/home_shell/views/home_shell_view.dart';

/// الجذر الرئيسي لتطبيق My Money بواجهة عربية كاملة واتجاه RTL.
class MyMoneyApp extends StatelessWidget {
  const MyMoneyApp({
    super.key,
    required this.appState,
    required this.repository,
    required this.notificationService,
    required this.backupService,
  });

  final AppStateViewModel appState;
  final MoneyRepository repository;
  final NotificationService notificationService;
  final BackupService backupService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Money',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [
        Locale('ar', 'EG'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShellView(
        appState: appState,
        repository: repository,
        notificationService: notificationService,
        backupService: backupService,
      ),
    );
  }
}

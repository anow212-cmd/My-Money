import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/money_repository.dart';
import '../../../data/services/backup_service.dart';
import '../../../data/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../accounts/view_models/accounts_view_model.dart';
import '../accounts/views/accounts_view.dart';
import '../daily_tracker/view_models/daily_tracker_view_model.dart';
import '../daily_tracker/views/daily_tracker_view.dart';
import '../dashboard/view_models/dashboard_view_model.dart';
import '../dashboard/views/dashboard_view.dart';
import '../settings/view_models/settings_view_model.dart';
import '../settings/views/settings_view.dart';

/// الهيكل الرئيسي للتطبيق مع شريط العنوان "My Money" وأيقونة الخصوصية والتنقل السفلي.
class HomeShellView extends StatefulWidget {
  const HomeShellView({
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
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  late final DailyTrackerViewModel _dailyTrackerVm;
  late final DashboardViewModel _dashboardVm;
  late final AccountsViewModel _accountsVm;
  late final SettingsViewModel _settingsVm;
  StreamSubscription<String>? _notificationSub;

  @override
  void initState() {
    super.initState();
    _dailyTrackerVm = DailyTrackerViewModel(
      repository: widget.repository,
      appState: widget.appState,
    );
    _dashboardVm = DashboardViewModel(
      repository: widget.repository,
      appState: widget.appState,
    );
    _accountsVm = AccountsViewModel(
      repository: widget.repository,
      appState: widget.appState,
    );
    _settingsVm = SettingsViewModel(
      appState: widget.appState,
      repository: widget.repository,
      notificationService: widget.notificationService,
      backupService: widget.backupService,
    );

    if (widget.notificationService.launchedFromNotification) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.appState.navigateToTodayEntry();
      });
    }

    _notificationSub =
        widget.notificationService.onNotificationTap.listen((payload) {
      if (payload == NotificationService.openTodayPayload) {
        widget.appState.navigateToTodayEntry();
      }
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    _dailyTrackerVm.dispose();
    _dashboardVm.dispose();
    _accountsVm.dispose();
    _settingsVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final currentIndex = widget.appState.currentTabIndex;
        final isHidden = widget.appState.isPrivacyHidden;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavyLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.tealBadge.withOpacity(0.7),
                    ),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: AppTheme.tealBadge,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'My Money',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    letterSpacing: 0.4,
                    color: AppTheme.dividerCreamGreen,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: isHidden ? 'إظهار الأرقام' : 'إخفاء الأرقام',
                onPressed: widget.appState.togglePrivacyMode,
                icon: Icon(
                  isHidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: isHidden
                      ? AppTheme.orangeBadge
                      : AppTheme.dividerCreamGreen,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: IndexedStack(
            index: currentIndex,
            children: [
              DailyTrackerView(
                viewModel: _dailyTrackerVm,
                appState: widget.appState,
              ),
              DashboardView(
                viewModel: _dashboardVm,
                appState: widget.appState,
              ),
              AccountsView(
                viewModel: _accountsVm,
                appState: widget.appState,
              ),
              SettingsView(
                viewModel: _settingsVm,
                appState: widget.appState,
              ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: widget.appState.setTabIndex,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                activeIcon: Icon(Icons.calendar_month),
                label: 'التتبع اليومي',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.pie_chart_outline_rounded),
                activeIcon: Icon(Icons.pie_chart_rounded),
                label: 'اعرف فلوسك',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet_outlined),
                activeIcon: Icon(Icons.account_balance_wallet),
                label: 'الحسابات والدخل',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'الإعدادات',
              ),
            ],
          ),
        );
      },
    );
  }
}

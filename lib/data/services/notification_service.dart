import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// خدمة الإشعارات اليومية المحلية لتذكير المستخدم بتسجيل مصاريفه.
class NotificationService {
  NotificationService();

  static const int dailyReminderId = 1001;
  static const String openTodayPayload = 'open_today_entry';
  static const String _channelId = 'my_money_daily_reminder';
  static const String _channelName = 'تذكير المصاريف اليومي';
  static const String _channelDesc =
      'إشعار يومي لتذكيرك بتسجيل مصاريفك في نهاية اليوم';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _payloadController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  bool _launchedFromNotification = false;

  Stream<String> get onNotificationTap => _payloadController.stream;
  bool get launchedFromNotification => _launchedFromNotification;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_launcher_foreground',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null && payload.isNotEmpty) {
          _payloadController.add(payload);
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails != null &&
        launchDetails.didNotificationLaunchApp &&
        launchDetails.notificationResponse?.payload == openTodayPayload) {
      _launchedFromNotification = true;
    }

    _initialized = true;
  }

  void _configureLocalTimezone() {
    final offset = DateTime.now().timeZoneOffset;
    if (offset.inHours == 2 || offset.inHours == 3) {
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
        return;
      } catch (_) {}
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      final zone = loc.timeZone(nowMs);
      if (zone.offset == offset.inMilliseconds) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  Future<bool> requestPermissions() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? true;
  }

  /// جدولة التذكير اليومي عند الساعة والدقيقة المحددة.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required bool enabled,
  }) async {
    await initialize();
    await _plugin.cancel(dailyReminderId);

    if (!enabled) return;

    await requestPermissions();

    final scheduledTime = _nextInstanceOfTime(hour, minute);
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_launcher_foreground',
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        dailyReminderId,
        'My Money: سجل مصاريفك النهارده عشان متنساش!',
        'اضغط هنا لتسجيل مصاريف اليوم بسرعة.',
        scheduledTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: openTodayPayload,
      );
    } on PlatformException {
      // تراجع آمن إلى الجدولة غير الدقيقة إذا لم تُمنح صلاحية المنبه الدقيق على أندرويد 14+
      await _plugin.zonedSchedule(
        dailyReminderId,
        'My Money: سجل مصاريفك النهارده عشان متنساش!',
        'اضغط هنا لتسجيل مصاريف اليوم بسرعة.',
        scheduledTime,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: openTodayPayload,
      );
    }
  }

  /// إرسال إشعار تجريبي فوري للتحقق من عمل الإشعارات والفتح المباشر لليوم.
  Future<void> showTestNotification() async {
    await initialize();
    await requestPermissions();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_launcher_foreground',
    );
    await _plugin.show(
      9999,
      'My Money: سجل مصاريفك النهارده عشان متنساش!',
      'إشعار تجريبي — اضغط لفتح تسجيل مصاريف اليوم.',
      const NotificationDetails(android: androidDetails),
      payload: openTodayPayload,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  void dispose() {
    _payloadController.close();
  }
}

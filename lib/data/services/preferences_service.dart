import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_settings.dart';

/// خدمة حفظ واسترجاع إعدادات التطبيق محلياً.
class PreferencesService {
  static const String _keyPrivacyMode = 'privacy_mode';
  static const String _keyReminderEnabled = 'daily_reminder_enabled';
  static const String _keyReminderHour = 'daily_reminder_hour';
  static const String _keyReminderMinute = 'daily_reminder_minute';
  static const String _keyCurrency = 'currency_symbol';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      privacyMode: prefs.getBool(_keyPrivacyMode) ?? false,
      dailyReminderEnabled: prefs.getBool(_keyReminderEnabled) ?? true,
      reminderHour: prefs.getInt(_keyReminderHour) ?? 21,
      reminderMinute: prefs.getInt(_keyReminderMinute) ?? 0,
      currencySymbol: prefs.getString(_keyCurrency) ?? 'ج.م',
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPrivacyMode, settings.privacyMode);
    await prefs.setBool(_keyReminderEnabled, settings.dailyReminderEnabled);
    await prefs.setInt(_keyReminderHour, settings.reminderHour);
    await prefs.setInt(_keyReminderMinute, settings.reminderMinute);
    await prefs.setString(_keyCurrency, settings.currencySymbol);
  }
}

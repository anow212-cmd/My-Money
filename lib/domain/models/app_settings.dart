/// إعدادات التطبيق المحلية (الخصوصية، التذكير اليومي، العملة).
class AppSettings {
  const AppSettings({
    this.privacyMode = false,
    this.dailyReminderEnabled = true,
    this.reminderHour = 21,
    this.reminderMinute = 0,
    this.currencySymbol = 'ج.م',
  });

  final bool privacyMode;
  final bool dailyReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String currencySymbol;

  AppSettings copyWith({
    bool? privacyMode,
    bool? dailyReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? currencySymbol,
  }) {
    return AppSettings(
      privacyMode: privacyMode ?? this.privacyMode,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'privacyMode': privacyMode,
      'dailyReminderEnabled': dailyReminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'currencySymbol': currencySymbol,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      privacyMode: json['privacyMode'] as bool? ?? false,
      dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? true,
      reminderHour: json['reminderHour'] as int? ?? 21,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      currencySymbol: json['currencySymbol'] as String? ?? 'ج.م',
    );
  }
}

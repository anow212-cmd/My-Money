import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/view_models/app_state_view_model.dart';
import '../view_models/settings_view_model.dart';

/// شاشة الإعدادات: التذكير اليومي، وضع الخصوصية، العملة، والنسخ الاحتياطي JSON/CSV.
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
    required this.appState,
  });

  final SettingsViewModel viewModel;
  final AppStateViewModel appState;

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'مساءً' : 'صباحاً';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final initial = TimeOfDay(
      hour: appState.settings.reminderHour,
      minute: appState.settings.reminderMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      await viewModel.setReminderTime(picked);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم ضبط التذكير اليومي على الساعة ${_formatTime(picked.hour, picked.minute)}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmAndRestore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardNavy,
        title: const Text('استيراد نسخة احتياطية'),
        content: const Text(
          'سيتم استبدال البيانات الحالية بالبيانات الموجودة في ملف النسخة الاحتياطية (JSON). هل تريد المتابعة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('استيراد واستبدال'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      final restored = await viewModel.importJsonBackup();
      if (context.mounted && restored) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم استيراد النسخة الاحتياطية بنجاح')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر استيراد الملف: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, appState]),
      builder: (context, _) {
        final settings = appState.settings;
        const currencies = ['ج.م', 'ر.س', 'د.إ', 'د.ك', r'$'];

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // الخصوصية والعملة
              _SettingsSectionCard(
                title: 'الخصوصية والعرض',
                icon: Icons.visibility_outlined,
                children: [
                  SwitchListTile(
                    value: settings.privacyMode,
                    activeColor: AppTheme.tealBadge,
                    title: const Text('إخفاء الأرقام (وضع الخصوصية)'),
                    subtitle: const Text(
                      'تحويل كافة المبالغ إلى نجوم (*****) عند فتح التطبيق أو بلمسة واحدة.',
                    ),
                    onChanged: (_) => appState.togglePrivacyMode(),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('العملة المستخدمة'),
                    trailing: DropdownButton<String>(
                      value: currencies.contains(settings.currencySymbol)
                          ? settings.currencySymbol
                          : currencies.first,
                      dropdownColor: AppTheme.cardNavy,
                      underline: const SizedBox.shrink(),
                      items: currencies
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) viewModel.setCurrency(val);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // الإشعارات اليومية الذكية
              _SettingsSectionCard(
                title: 'الإشعارات اليومية الذكية',
                icon: Icons.notifications_active_outlined,
                children: [
                  SwitchListTile(
                    value: settings.dailyReminderEnabled,
                    activeColor: AppTheme.orangeBadge,
                    title: const Text('تذكير تسجيل المصاريف اليومي'),
                    subtitle: const Text(
                      '"My Money: سجل مصاريفك النهارده عشان متنساش!"',
                    ),
                    onChanged: viewModel.setReminderEnabled,
                  ),
                  const Divider(),
                  ListTile(
                    enabled: settings.dailyReminderEnabled,
                    leading: const Icon(
                      Icons.access_time_outlined,
                      color: AppTheme.orangeBadge,
                    ),
                    title: const Text('وقت التذكير اليومي'),
                    subtitle: Text(
                      _formatTime(
                        settings.reminderHour,
                        settings.reminderMinute,
                      ),
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: settings.dailyReminderEnabled
                        ? () => _pickReminderTime(context)
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: OutlinedButton.icon(
                      onPressed: viewModel.sendTestNotification,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.tealBadge,
                        side: const BorderSide(color: AppTheme.tealBadge),
                      ),
                      icon: const Icon(Icons.notifications_outlined),
                      label: const Text('إرسال إشعار تجريبي الآن'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),

              const SizedBox(height: 12),

              // النسخ الاحتياطي المحلي JSON و CSV
              _SettingsSectionCard(
                title: 'النسخ الاحتياطي وتصدير البيانات',
                icon: Icons.backup_outlined,
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.save_alt_outlined,
                      color: AppTheme.tealBadge,
                    ),
                    title: const Text('تصدير نسخة احتياطية كاملة (JSON)'),
                    subtitle: const Text(
                      'حفظ ومشاركة الحسابات والمصاريف والدخل والتحويلات.',
                    ),
                    onTap: viewModel.isBusy
                        ? null
                        : () async {
                            try {
                              await viewModel.exportJsonBackup();
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('خطأ في التصدير: $e')),
                                );
                              }
                            }
                          },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.table_chart_outlined,
                      color: AppTheme.greenIncomeBadge,
                    ),
                    title: const Text('تصدير تقرير جدول بيانات (CSV)'),
                    subtitle: const Text(
                      'ملف متوافق مع Excel باللغة العربية لجميع معاملاتك.',
                    ),
                    onTap: viewModel.isBusy
                        ? null
                        : () async {
                            try {
                              await viewModel.exportCsvReport();
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('خطأ في التصدير: $e')),
                                );
                              }
                            }
                          },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.restore_outlined,
                      color: AppTheme.orangeBadge,
                    ),
                    title: const Text('استيراد نسخة احتياطية (JSON)'),
                    subtitle: const Text(
                      'استعادة بياناتك من ملف JSON محفوظ مسبقاً.',
                    ),
                    onTap: viewModel.isBusy
                        ? null
                        : () => _confirmAndRestore(context),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.dividerCreamGreen.withOpacity(0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.tealBadge, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dividerCreamGreen,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

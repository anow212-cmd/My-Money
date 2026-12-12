import 'account.dart';
import 'app_settings.dart';
import 'transaction_record.dart';
import 'transfer_record.dart';

/// حزمة النسخة الاحتياطية الكاملة بصيغة JSON.
class BackupData {
  const BackupData({
    required this.version,
    required this.exportedAt,
    required this.accounts,
    required this.transactions,
    required this.transfers,
    this.settings,
  });

  final int version;
  final DateTime exportedAt;
  final List<Account> accounts;
  final List<TransactionRecord> transactions;
  final List<TransferRecord> transfers;
  final AppSettings? settings;

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'app': 'My Money',
      'exportedAt': exportedAt.toIso8601String(),
      'accounts': accounts.map((a) => a.toMap()).toList(),
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'transfers': transfers.map((t) => t.toMap()).toList(),
      if (settings != null) 'settings': settings!.toJson(),
    };
  }

  factory BackupData.fromJson(Map<String, dynamic> json) {
    final accountsRaw = (json['accounts'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final txRaw = (json['transactions'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final trRaw = (json['transfers'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final settingsRaw = json['settings'] != null
        ? Map<String, dynamic>.from(json['settings'] as Map)
        : null;

    return BackupData(
      version: json['version'] as int? ?? 1,
      exportedAt: json['exportedAt'] != null
          ? DateTime.parse(json['exportedAt'] as String)
          : DateTime.now(),
      accounts: accountsRaw.map(Account.fromMap).toList(),
      transactions: txRaw.map(TransactionRecord.fromMap).toList(),
      transfers: trRaw.map(TransferRecord.fromMap).toList(),
      settings: settingsRaw != null ? AppSettings.fromJson(settingsRaw) : null,
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/models/account.dart';
import '../../domain/models/backup_data.dart';
import '../../domain/models/transaction_record.dart';
import '../../domain/models/transfer_record.dart';

/// خدمة تصدير واستيراد النسخ الاحتياطية بصيغتي JSON و CSV.
class BackupService {
  /// بناء محتوى JSON الكامل للنسخة الاحتياطية.
  String encodeJsonBackup(BackupData backup) {
    return const JsonEncoder.withIndent('  ').convert(backup.toJson());
  }

  /// تحليل محتوى JSON والتحقق من صلاحيته.
  BackupData decodeJsonBackup(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('صيغة ملف النسخة الاحتياطية غير صالحة');
    }
    return BackupData.fromJson(decoded);
  }

  /// بناء ملف CSV بترميز UTF-8 BOM ليدعم اللغة العربية في Excel بسلاسة.
  String encodeCsvReport({
    required List<Account> accounts,
    required List<TransactionRecord> transactions,
    required List<TransferRecord> transfers,
  }) {
    final accountNames = {for (final a in accounts) a.id: a.name};
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(
      'النوع,التاريخ,الوصف,القسم الرئيسي,التصنيف الفرعي,المبلغ,من/على حساب,إلى حساب,ملاحظات',
    );

    for (final tx in transactions) {
      final dateStr = _fmtDate(tx.date);
      final accountName = accountNames[tx.accountId] ?? tx.accountId;
      if (tx.isExpense) {
        buffer.writeln([
          'مصروف',
          dateStr,
          _csvEscape(tx.title),
          _csvEscape(tx.expenseSection?.arabicName ?? ''),
          _csvEscape(tx.expenseSubCategory?.arabicName ?? ''),
          tx.amount.toStringAsFixed(2),
          _csvEscape(accountName),
          '',
          _csvEscape(tx.note ?? ''),
        ].join(','));
      } else {
        buffer.writeln([
          'دخل',
          dateStr,
          _csvEscape(tx.title),
          'الفلوس الداخلة',
          _csvEscape(tx.incomeCategory?.arabicName ?? ''),
          tx.amount.toStringAsFixed(2),
          _csvEscape(accountName),
          '',
          _csvEscape(tx.note ?? ''),
        ].join(','));
      }
    }

    for (final tr in transfers) {
      final fromName = accountNames[tr.fromAccountId] ?? tr.fromAccountId;
      final toName = accountNames[tr.toAccountId] ?? tr.toAccountId;
      buffer.writeln([
        'تحويل',
        _fmtDate(tr.date),
        'تحويل بين الحسابات',
        'تحويلات',
        'تحويل داخلي',
        tr.amount.toStringAsFixed(2),
        _csvEscape(fromName),
        _csvEscape(toName),
        _csvEscape(tr.note ?? ''),
      ].join(','));
    }

    return buffer.toString();
  }

  /// تصدير ومشاركة ملف JSON.
  Future<String> exportAndShareJson(BackupData backup) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = _fileTimestamp(DateTime.now());
    final filePath = p.join(dir.path, 'my_money_backup_$stamp.json');
    final file = File(filePath);
    await file.writeAsString(encodeJsonBackup(backup), encoding: utf8);

    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'نسخة احتياطية - My Money',
    );
    return filePath;
  }

  /// تصدير ومشاركة تقرير CSV.
  Future<String> exportAndShareCsv({
    required List<Account> accounts,
    required List<TransactionRecord> transactions,
    required List<TransferRecord> transfers,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = _fileTimestamp(DateTime.now());
    final filePath = p.join(dir.path, 'my_money_report_$stamp.csv');
    final file = File(filePath);
    final csv = encodeCsvReport(
      accounts: accounts,
      transactions: transactions,
      transfers: transfers,
    );
    await file.writeAsString(csv, encoding: utf8);

    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'تقرير معاملات - My Money',
    );
    return filePath;
  }

  /// اختيار ملف JSON من الجهاز وقراءته للاستعادة.
  Future<BackupData?> pickAndReadJsonBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return null;

    final path = result.files.single.path;
    if (path == null) return null;

    final content = await File(path).readAsString(encoding: utf8);
    return decodeJsonBackup(content);
  }

  String _csvEscape(String value) {
    final sanitized = value.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
    if (sanitized.contains(',') || sanitized.contains('"')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }

  String _fmtDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _fileTimestamp(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '$y$m${day}_$hh$mm';
  }
}

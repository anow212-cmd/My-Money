import '../models/expense_category.dart';

/// نتيجة التحليل السريع لنص مصروف (الاسم والمبلغ إن وُجدا).
class QuickExpenseParseResult {
  const QuickExpenseParseResult({
    required this.title,
    this.amount,
    required this.subCategory,
    required this.matchedAutomatically,
  });

  final String title;
  final double? amount;
  final ExpenseSubCategory subCategory;
  final bool matchedAutomatically;
}

/// مصنف ذكي يعتمد على قاموس كلمات مفتاحية لتحديد القسم والبند تلقائياً.
class SmartClassifier {
  SmartClassifier._();

  static const Map<ExpenseSubCategory, List<String>> _keywordDictionary = {
    // الثابت
    ExpenseSubCategory.rent: [
      'ايجار',
      'إيجار',
      'سكن',
      'شقة',
      'قسط شقة',
      'كمبوند',
      'صيانة عمارة',
      'بواب',
    ],
    ExpenseSubCategory.bills: [
      'فاتورة',
      'فواتير',
      'كهرباء',
      'نور',
      'مياه',
      'ميه',
      'غاز',
      'انترنت',
      'إنترنت',
      'نت',
      'واي فاي',
      'موبايل',
      'رصيد',
      'شحن',
      'تليفون',
      'ضريبة',
    ],
    ExpenseSubCategory.subscriptions: [
      'اشتراك',
      'اشتراكات',
      'باقة',
      'نتفليكس',
      'netflix',
      'شاهد',
      'سبوتيفاي',
      'spotify',
      'يوتيوب',
      'جيم',
      'gym',
      'نادي',
      'كورس',
      'ابل',
      'جوجل',
    ],

    // الأساسي
    ExpenseSubCategory.food: [
      'فطار',
      'فطور',
      'غداء',
      'غدا',
      'عشاء',
      'عشا',
      'اكل',
      'أكل',
      'طعام',
      'سوبر ماركت',
      'سوبرماركت',
      'ماركت',
      'بقالة',
      'خضار',
      'فاكهة',
      'فواكه',
      'عيش',
      'خبز',
      'فرن',
      'لحمة',
      'فراخ',
      'سمك',
      'جبنة',
      'لبن',
      'حليب',
      'بيض',
      'فول',
      'طعمية',
      'كشري',
      'سندوتش',
      'مطعم',
      'ديليفري',
      'طلبات',
    ],
    ExpenseSubCategory.transport: [
      'مواصلات',
      'مواصلة',
      'اوبر',
      'أوبر',
      'uber',
      'كريم',
      'ان درايف',
      'ديدي',
      'مترو',
      'قطر',
      'قطار',
      'اتوبيس',
      'أتوبيس',
      'ميكروباص',
      'تاكسي',
      'توكتوك',
      'بنزين',
      'سولار',
      'تفويل',
      'ركنة',
      'جراج',
      'سايس',
      'كارته',
      'صيانة عربية',
    ],
    ExpenseSubCategory.health: [
      'صحة',
      'دواء',
      'ادوية',
      'أدوية',
      'صيدلية',
      'دكتور',
      'طبيب',
      'كشف',
      'عيادة',
      'مستشفى',
      'تحليل',
      'تحاليل',
      'اشعة',
      'أشعة',
      'علاج',
      'اسنان',
      'أسنان',
      'نظارة',
      'فيتامين',
    ],

    // الحياة
    ExpenseSubCategory.cafe: [
      'كافيه',
      'كافي',
      'قهوة',
      'نسكافيه',
      'لاتيه',
      'اسبريسو',
      'كابتشينو',
      'شاي',
      'عصير',
      'مشروب',
      'ستاربكس',
      'ايس كريم',
      'آيس كريم',
      'حاجة ساقعة',
      'حلويات',
      'كيك',
    ],
    ExpenseSubCategory.outings: [
      'خروجة',
      'خروجات',
      'فسحة',
      'سينما',
      'فيلم',
      'سفر',
      'رحلة',
      'ساحل',
      'شاطئ',
      'كافيهات',
      'عزومة',
      'ملاهي',
      'تذكرة',
      'حفلة',
      'حلاقة',
      'حلاق',
      'كوافير',
      'سبا',
      'عناية',
    ],
    ExpenseSubCategory.shopping: [
      'تسوق',
      'شراء',
      'لبس',
      'ملابس',
      'هدوم',
      'جزمة',
      'حذاء',
      'شنطة',
      'مول',
      'امازون',
      'أمازون',
      'نون',
      'هدية',
      'هدايا',
      'برفان',
      'عطر',
      'ميكب',
      'اكسسوار',
      'موبايل جديد',
      'لابتوب',
    ],
    ExpenseSubCategory.other: [
      'ملاحظات',
      'اخري',
      'أخرى',
      'متنوع',
      'متنوعات',
      'نثريات',
      'فكة',
      'اكرامية',
      'بقشيش',
    ],

    // الادخار والعطاء
    ExpenseSubCategory.saving: [
      'تحويش',
      'حصالة',
      'ادخار',
      'توفير',
      'شهادة',
      'وديعة',
      'صندوق',
    ],
    ExpenseSubCategory.goals: [
      'هدف',
      'اهداف',
      'أهداف',
      'استثمار',
      'بورصة',
      'اسهم',
      'أسهم',
      'ثاندر',
      'دهب',
      'ذهب',
      'سبيكة',
      'دولار',
    ],
    ExpenseSubCategory.safety: [
      'امان',
      'أمان',
      'طوارئ',
      'احتياطي',
      'تامين',
      'تأمين',
      'صندوق طوارئ',
    ],
    ExpenseSubCategory.charity: [
      'عشور',
      'تبرع',
      'تبرعات',
      'صدقة',
      'صدقه',
      'زكاة',
      'عطاء',
      'خير',
      'جمعية',
      'رسالة',
      'مسجد',
      'كنيسة',
      'مستشفى خيري',
    ],
  };

  /// تطبيع النص العربي لتسهيل مطابقة الكلمات المفتاحية.
  static String normalizeArabic(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  /// تحويل الأرقام العربية الهندية إلى أرقام إنجليزية للتحليل الرقمي.
  static String normalizeDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = input.replaceAll('٫', '.').replaceAll(',', '.');
    for (var i = 0; i < arabicDigits.length; i++) {
      result = result.replaceAll(arabicDigits[i], i.toString());
    }
    return result;
  }

  /// تصنيف البند تلقائياً بناءً على النص المدخل.
  static ({ExpenseSubCategory subCategory, bool matched}) classify(
    String text,
  ) {
    final normalizedInput = normalizeArabic(text);
    if (normalizedInput.isEmpty) {
      return (subCategory: ExpenseSubCategory.other, matched: false);
    }

    for (final entry in _keywordDictionary.entries) {
      for (final keyword in entry.value) {
        final normalizedKeyword = normalizeArabic(keyword);
        if (normalizedInput.contains(normalizedKeyword)) {
          return (subCategory: entry.key, matched: true);
        }
      }
    }

    return (subCategory: ExpenseSubCategory.other, matched: false);
  }

  /// تحليل سطر سريع مثل "مواصلات 80" أو "فطار 34" لاستخراج العنوان والمبلغ والتصنيف.
  static QuickExpenseParseResult parseQuickInput(String rawInput) {
    final normalizedDigits = normalizeDigits(rawInput).trim();
    final numberRegex = RegExp(r'(\d+(?:\.\d+)?)');
    final match = numberRegex.firstMatch(normalizedDigits);

    double? amount;
    String title = rawInput.trim();

    if (match != null) {
      amount = double.tryParse(match.group(1)!);
      title = normalizedDigits
          .replaceFirst(match.group(0)!, '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    final classification = classify(title.isNotEmpty ? title : rawInput);
    return QuickExpenseParseResult(
      title: title.isEmpty ? rawInput.trim() : title,
      amount: amount,
      subCategory: classification.subCategory,
      matchedAutomatically: classification.matched,
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/expense_category.dart';
import '../../../domain/models/income_category.dart';
import '../theme/app_theme.dart';

/// أيقونات خطية ثنائية اللون (Outline Icons) مطابقة لتصميم الصورة المرفقة.
class ExpenseSubCategoryIcon extends StatelessWidget {
  const ExpenseSubCategoryIcon({
    super.key,
    required this.subCategory,
    this.size = 42,
  });

  final ExpenseSubCategory subCategory;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ExpenseIconPainter(subCategory: subCategory),
      ),
    );
  }
}

/// أيقونات خطية لبنود الدخل باللون الأخضر والخطوط المتناسقة.
class IncomeCategoryIcon extends StatelessWidget {
  const IncomeCategoryIcon({
    super.key,
    required this.category,
    this.size = 38,
  });

  final IncomeCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final IconData iconData;
    switch (category) {
      case IncomeCategory.salary:
        iconData = Icons.payments_outlined;
      case IncomeCategory.certificateInterest:
        iconData = Icons.account_balance_outlined;
      case IncomeCategory.sideWork:
        iconData = Icons.work_outline_rounded;
      case IncomeCategory.otherIncome:
        iconData = Icons.add_card_outlined;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.greenIncomeBadge.withOpacity(0.8),
          width: 1.6,
        ),
        color: AppTheme.greenIncomeBadge.withOpacity(0.1),
      ),
      child: Icon(
        iconData,
        size: size * 0.56,
        color: AppTheme.dividerCreamGreen,
      ),
    );
  }
}

class _ExpenseIconPainter extends CustomPainter {
  const _ExpenseIconPainter({required this.subCategory});

  final ExpenseSubCategory subCategory;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sw = (w * 0.048).clamp(1.4, 2.4);

    final lightLine = Paint()
      ..color = const Color(0xFFE2F1EC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final tealLine = Paint()
      ..color = AppTheme.tealBadge
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final orangeLine = Paint()
      ..color = AppTheme.orangeBadge
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final orangeFill = Paint()
      ..color = AppTheme.orangeBadge
      ..style = PaintingStyle.fill;

    switch (subCategory) {
      case ExpenseSubCategory.rent:
        _paintRent(canvas, w, h, lightLine, orangeLine);
      case ExpenseSubCategory.bills:
        _paintBills(canvas, w, h, tealLine, orangeLine, orangeFill);
      case ExpenseSubCategory.subscriptions:
        _paintSubscriptions(canvas, w, h, lightLine, orangeLine, orangeFill);
      case ExpenseSubCategory.food:
        _paintFood(canvas, w, h, tealLine, lightLine, orangeLine);
      case ExpenseSubCategory.transport:
        _paintTransport(canvas, w, h, tealLine, lightLine, orangeLine);
      case ExpenseSubCategory.health:
        _paintHealth(canvas, w, h, lightLine, orangeLine);
      case ExpenseSubCategory.cafe:
        _paintCafe(canvas, w, h, lightLine, orangeFill);
      case ExpenseSubCategory.outings:
        _paintOutings(canvas, w, h, orangeLine, lightLine);
      case ExpenseSubCategory.shopping:
        _paintShopping(canvas, w, h, orangeLine, lightLine);
      case ExpenseSubCategory.other:
        _paintOther(canvas, w, h, lightLine, orangeLine);
      case ExpenseSubCategory.saving:
        _paintSaving(canvas, w, h, lightLine, orangeLine);
      case ExpenseSubCategory.goals:
        _paintGoals(canvas, w, h, tealLine, orangeLine);
      case ExpenseSubCategory.safety:
        _paintSafety(canvas, w, h, tealLine, orangeLine);
      case ExpenseSubCategory.charity:
        _paintCharity(canvas, w, h, tealLine, orangeLine);
    }
  }

  void _paintRent(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orange,
  ) {
    // سقف وجدران المنزل
    final house = Path()
      ..moveTo(w * 0.14, h * 0.46)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.86, h * 0.46);
    canvas.drawPath(house, light);

    // مدخنة
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.68, h * 0.30)
        ..lineTo(w * 0.68, h * 0.20)
        ..lineTo(w * 0.77, h * 0.20)
        ..lineTo(w * 0.77, h * 0.37),
      orange,
    );

    // جسم البيت
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.22, h * 0.42)
        ..lineTo(w * 0.22, h * 0.84)
        ..lineTo(w * 0.78, h * 0.84)
        ..lineTo(w * 0.78, h * 0.42),
      light,
    );

    // الباب البرتقالي
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.41, h * 0.57, w * 0.59, h * 0.84),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      ),
      orange,
    );
  }

  void _paintBills(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint orange,
    Paint orangeFill,
  ) {
    // ورقة الفاتورة ذات الزاوية المطوية
    final doc = Path()
      ..moveTo(w * 0.24, h * 0.14)
      ..lineTo(w * 0.62, h * 0.14)
      ..lineTo(w * 0.78, h * 0.30)
      ..lineTo(w * 0.78, h * 0.86)
      ..lineTo(w * 0.24, h * 0.86)
      ..close();
    canvas.drawPath(doc, teal);

    // ثنية الورقة
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.62, h * 0.14)
        ..lineTo(w * 0.62, h * 0.30)
        ..lineTo(w * 0.78, h * 0.30),
      orange,
    );

    // رمز البرق للكهرباء والفواتير
    final bolt = Path()
      ..moveTo(w * 0.53, h * 0.32)
      ..lineTo(w * 0.40, h * 0.52)
      ..lineTo(w * 0.50, h * 0.52)
      ..lineTo(w * 0.45, h * 0.68)
      ..lineTo(w * 0.60, h * 0.48)
      ..lineTo(w * 0.50, h * 0.48)
      ..close();
    canvas.drawPath(bolt, orangeFill);

    // خطوط أسفل الورقة
    canvas.drawLine(
      Offset(w * 0.34, h * 0.76),
      Offset(w * 0.68, h * 0.76),
      teal,
    );
  }

  void _paintSubscriptions(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orange,
    Paint orangeFill,
  ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.15, h * 0.20, w * 0.85, h * 0.80),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, light);
    canvas.drawLine(
      Offset(w * 0.15, h * 0.34),
      Offset(w * 0.85, h * 0.34),
      light,
    );
    // دائرة زر التشغيل
    canvas.drawCircle(Offset(w * 0.50, h * 0.57), w * 0.14, orange);
    final play = Path()
      ..moveTo(w * 0.46, h * 0.50)
      ..lineTo(w * 0.57, h * 0.57)
      ..lineTo(w * 0.46, h * 0.64)
      ..close();
    canvas.drawPath(play, orangeFill);
  }

  void _paintFood(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint light,
    Paint orange,
  ) {
    // خطوط البخار الثلاثة
    for (final xFactor in [0.38, 0.50, 0.62]) {
      final path = Path()
        ..moveTo(w * xFactor, h * 0.34)
        ..quadraticBezierTo(
          w * (xFactor - 0.04),
          h * 0.26,
          w * xFactor,
          h * 0.18,
        );
      canvas.drawPath(path, light);
    }
    // حافة الطعام البرتقالية
    canvas.drawArc(
      Rect.fromLTRB(w * 0.20, h * 0.38, w * 0.80, h * 0.56),
      math.pi,
      math.pi,
      false,
      orange,
    );
    // وعاء الطعام
    final bowl = Path()
      ..moveTo(w * 0.16, h * 0.48)
      ..lineTo(w * 0.84, h * 0.48)
      ..arcToPoint(
        Offset(w * 0.16, h * 0.48),
        radius: Radius.circular(w * 0.36),
        clockwise: true,
      );
    canvas.drawPath(bowl, teal);
    canvas.drawLine(
      Offset(w * 0.36, h * 0.84),
      Offset(w * 0.64, h * 0.84),
      teal,
    );
  }

  void _paintTransport(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint light,
    Paint orange,
  ) {
    // سقف السيارة
    final roof = Path()
      ..moveTo(w * 0.24, h * 0.46)
      ..lineTo(w * 0.33, h * 0.26)
      ..lineTo(w * 0.67, h * 0.26)
      ..lineTo(w * 0.76, h * 0.46);
    canvas.drawPath(roof, light);

    // جسم السيارة
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.16, h * 0.46, w * 0.84, h * 0.72),
        const Radius.circular(7),
      ),
      teal,
    );

    // الكشافات الأمامية
    canvas.drawCircle(Offset(w * 0.28, h * 0.59), w * 0.055, orange);
    canvas.drawCircle(Offset(w * 0.72, h * 0.59), w * 0.055, orange);

    // الإطارات
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.72, w * 0.34, h * 0.82),
        const Radius.circular(3),
      ),
      teal,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.66, h * 0.72, w * 0.78, h * 0.82),
        const Radius.circular(3),
      ),
      teal,
    );
  }

  void _paintHealth(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orange,
  ) {
    // غطاء العبوة
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.27, h * 0.16, w * 0.57, h * 0.27),
        const Radius.circular(3),
      ),
      light,
    );
    // جسم العبوة الدوائية
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.30, w * 0.62, h * 0.82),
        const Radius.circular(7),
      ),
      light,
    );
    // علامة + الطبية
    canvas.drawLine(
      Offset(w * 0.42, h * 0.46),
      Offset(w * 0.42, h * 0.66),
      orange,
    );
    canvas.drawLine(
      Offset(w * 0.32, h * 0.56),
      Offset(w * 0.52, h * 0.56),
      orange,
    );
    // كبسولة بجانب العبوة
    canvas.save();
    canvas.translate(w * 0.73, h * 0.68);
    canvas.rotate(-0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.26, height: w * 0.14),
        Radius.circular(w * 0.07),
      ),
      orange,
    );
    canvas.restore();
  }

  void _paintCafe(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orangeFill,
  ) {
    // غطاء الكوب
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.24, h * 0.18, w * 0.76, h * 0.28),
        const Radius.circular(4),
      ),
      light,
    );
    canvas.drawLine(
      Offset(w * 0.20, h * 0.30),
      Offset(w * 0.80, h * 0.30),
      light,
    );
    // جسم الكوب
    final cup = Path()
      ..moveTo(w * 0.26, h * 0.30)
      ..lineTo(w * 0.33, h * 0.84)
      ..lineTo(w * 0.67, h * 0.84)
      ..lineTo(w * 0.74, h * 0.30);
    canvas.drawPath(cup, light);
    // الدائرة البرتقالية في المنتصف
    canvas.drawCircle(Offset(w * 0.50, h * 0.56), w * 0.11, orangeFill);
  }

  void _paintOutings(
    Canvas canvas,
    double w,
    double h,
    Paint orange,
    Paint light,
  ) {
    // تذكرة خروج وسينما
    final ticket = Path()
      ..moveTo(w * 0.16, h * 0.30)
      ..lineTo(w * 0.84, h * 0.30)
      ..lineTo(w * 0.84, h * 0.44)
      ..arcToPoint(
        Offset(w * 0.84, h * 0.58),
        radius: Radius.circular(w * 0.07),
        clockwise: false,
      )
      ..lineTo(w * 0.84, h * 0.72)
      ..lineTo(w * 0.16, h * 0.72)
      ..lineTo(w * 0.16, h * 0.58)
      ..arcToPoint(
        Offset(w * 0.16, h * 0.44),
        radius: Radius.circular(w * 0.07),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(ticket, orange);

    // نجمة داخل التذكرة
    final star = Path();
    final cx = w * 0.50;
    final cy = h * 0.51;
    final rOuter = w * 0.13;
    final rInner = w * 0.055;
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? rOuter : rInner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    canvas.drawPath(star, light);
  }

  void _paintShopping(
    Canvas canvas,
    double w,
    double h,
    Paint orange,
    Paint light,
  ) {
    // مقبض حقيبة التسوق
    canvas.drawArc(
      Rect.fromLTRB(w * 0.35, h * 0.16, w * 0.65, h * 0.44),
      math.pi,
      math.pi,
      false,
      orange,
    );
    // جسم الحقيبة
    final bag = Path()
      ..moveTo(w * 0.24, h * 0.34)
      ..lineTo(w * 0.76, h * 0.34)
      ..lineTo(w * 0.82, h * 0.84)
      ..lineTo(w * 0.18, h * 0.84)
      ..close();
    canvas.drawPath(bag, orange);
    canvas.drawCircle(Offset(w * 0.36, h * 0.42), w * 0.025, light);
    canvas.drawCircle(Offset(w * 0.64, h * 0.42), w * 0.025, light);
  }

  void _paintOther(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orange,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.18, w * 0.78, h * 0.82),
        const Radius.circular(6),
      ),
      light,
    );
    canvas.drawLine(
      Offset(w * 0.34, h * 0.38),
      Offset(w * 0.66, h * 0.38),
      orange,
    );
    canvas.drawLine(
      Offset(w * 0.34, h * 0.52),
      Offset(w * 0.66, h * 0.52),
      light,
    );
    canvas.drawLine(
      Offset(w * 0.34, h * 0.66),
      Offset(w * 0.54, h * 0.66),
      light,
    );
  }

  void _paintSaving(
    Canvas canvas,
    double w,
    double h,
    Paint light,
    Paint orange,
  ) {
    // غطاء البرطمان
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.30, h * 0.16, w * 0.70, h * 0.26),
        const Radius.circular(3),
      ),
      light,
    );
    // جسم برطمان التحويش
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.22, h * 0.28, w * 0.78, h * 0.84),
        const Radius.circular(9),
      ),
      light,
    );
    // عملات داخل البرطمان
    canvas.drawCircle(Offset(w * 0.42, h * 0.52), w * 0.10, orange);
    canvas.drawOval(
      Rect.fromLTRB(w * 0.44, h * 0.64, w * 0.70, h * 0.76),
      orange,
    );
  }

  void _paintGoals(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint orange,
  ) {
    final center = Offset(w * 0.48, h * 0.54);
    canvas.drawCircle(center, w * 0.30, teal);
    canvas.drawCircle(center, w * 0.19, teal);
    canvas.drawCircle(center, w * 0.08, orange);
    // سهم الهدف
    canvas.drawLine(center, Offset(w * 0.84, h * 0.18), orange);
    canvas.drawLine(
      Offset(w * 0.74, h * 0.18),
      Offset(w * 0.84, h * 0.18),
      orange,
    );
    canvas.drawLine(
      Offset(w * 0.84, h * 0.18),
      Offset(w * 0.84, h * 0.28),
      orange,
    );
  }

  void _paintSafety(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint orange,
  ) {
    // درع الأمان
    final shield = Path()
      ..moveTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.80, h * 0.28)
      ..quadraticBezierTo(w * 0.79, h * 0.66, w * 0.50, h * 0.84)
      ..quadraticBezierTo(w * 0.21, h * 0.66, w * 0.20, h * 0.28)
      ..close();
    canvas.drawPath(shield, teal);

    // قفل داخل الدرع
    canvas.drawArc(
      Rect.fromLTRB(w * 0.41, h * 0.36, w * 0.59, h * 0.52),
      math.pi,
      math.pi,
      false,
      orange,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.36, h * 0.46, w * 0.64, h * 0.66),
        const Radius.circular(4),
      ),
      orange,
    );
  }

  void _paintCharity(
    Canvas canvas,
    double w,
    double h,
    Paint teal,
    Paint orange,
  ) {
    // قلب العطاء
    final heart = Path()
      ..moveTo(w * 0.50, h * 0.78)
      ..cubicTo(
        w * 0.18,
        h * 0.56,
        w * 0.18,
        h * 0.24,
        w * 0.50,
        h * 0.36,
      )
      ..cubicTo(
        w * 0.82,
        h * 0.24,
        w * 0.82,
        h * 0.56,
        w * 0.50,
        h * 0.78,
      );
    canvas.drawPath(heart, teal);

    // لمسة برتقالية في منتصف القلب
    canvas.drawCircle(Offset(w * 0.50, h * 0.49), w * 0.075, orange);
  }

  @override
  bool shouldRepaint(covariant _ExpenseIconPainter oldDelegate) {
    return oldDelegate.subCategory != subCategory;
  }
}

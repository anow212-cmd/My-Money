import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// شارة القسم الملونة المطابقة لتصميم الصورة المرفقة مع الخط العمودي الفاصل.
class SectionBadge extends StatelessWidget {
  const SectionBadge({
    super.key,
    required this.label,
    required this.color,
    this.showVerticalBar = true,
    this.width = 96,
  });

  final String label;
  final Color color;
  final bool showVerticalBar;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.backgroundNavy,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
              height: 1.2,
            ),
          ),
        ),
        if (showVerticalBar) ...[
          const SizedBox(width: 10),
          Container(
            width: 1.8,
            height: 62,
            decoration: BoxDecoration(
              color: color.withOpacity(0.75),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ],
    );
  }
}

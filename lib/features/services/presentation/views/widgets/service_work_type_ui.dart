import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/theme.dart';

/// شارة نوع العمل (نص + لون حسب التصنيف).
class ServiceWorkTypeChip extends StatelessWidget {
  const ServiceWorkTypeChip({super.key, required this.workType});
  final WorkType workType;

  @override
  Widget build(BuildContext context) {
    final overlayBg = context.isDark
        ? Colors.black.withValues(alpha: 0.55)
        : context.themeData.colorScheme.surface.withValues(alpha: 0.92);
    final borderColor = context.isDark
        ? Colors.white.withValues(alpha: 0.22)
        : context.customColors!.blackAndWhite!.withValues(alpha: 0.12);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(100.r),
        color: overlayBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.35 : 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        workType.titleAr,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.isDark ? Colors.white.withValues(alpha: 0.95) : null,
          fontFamily: defaultFontFamilyMedium,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';

class TermsAndPrivacyTitlesAndSubTitles extends StatelessWidget {
  const TermsAndPrivacyTitlesAndSubTitles({
    super.key,
    required this.title,
    required this.subtitles,
    this.isTermsPage = false,
  });

  final String title;
  final List<String> subtitles;
  final bool isTermsPage;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isTermsPage
            ? _titleWithBackgroundColor(context)
            : Text(
                title,
                style: context.textTheme.titleLarge?.copyWith(
                  fontFamily: defaultFontFamilySemiBold,
                ),
              ),
        SizedBox(height: 5.h),
        ...List.generate(subtitles.length, (index) {
          return Text(
            '• ${subtitles[index]}',
            style: context.textTheme.bodyLarge,
          );
        }),
      ],
    );
  }

  FractionallySizedBox _titleWithBackgroundColor(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 1,
      child: ColoredBox(
        color:
            context.isDark ? AppColors.kPrimaryColor500 : AppColors.kPrimaryColor200.withValues(),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: context.textTheme.titleLarge?.copyWith(
              fontFamily: defaultFontFamilySemiBold,
            ),
          ),
        ),
      ),
    );
  }
}

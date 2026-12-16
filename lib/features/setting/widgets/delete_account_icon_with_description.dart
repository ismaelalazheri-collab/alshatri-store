import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';

class DeleteAccountIconWithDescription extends StatelessWidget {
  const DeleteAccountIconWithDescription({super.key, required this.description});
  final String description;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 35.r,
          backgroundColor: AppColors.errorDeepColor,
          child: const Icon(
            AppIcons.deleteFilled,
            color: AppColors.white,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          'حذف حسابي!',
          style: context.textTheme.titleLarge,
        ),
        SizedBox(height: 10.h),
        Text(
          description,
          style: context.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: defaultPadding.h * 4),
      ],
    );
  }
}

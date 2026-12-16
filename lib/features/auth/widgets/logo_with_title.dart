import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LogoWithTitle extends StatelessWidget {
  const LogoWithTitle({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: defaultPadding * 2),
        AspectRatio(
          aspectRatio: 16 / 10,
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            radius: 90.r,
            backgroundImage: const AssetImage(ImagesConstants.logo),
          ),
        ),
        SizedBox(height: defaultPadding.h),
        Text(
          title,
          style: context.textTheme.headlineSmall?.copyWith(
            color: context.textTheme.titleLarge!.color,
            fontSize: 23.sp,
          ),
        ),
        SizedBox(height: defaultPadding.h),
      ],
    );
  }
}

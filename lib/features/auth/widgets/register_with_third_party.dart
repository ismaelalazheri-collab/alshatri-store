import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/theme/app_colors.dart';

class RegisterWithThirdParty extends StatelessWidget {
  const RegisterWithThirdParty({super.key, required this.onTapApple, required this.onTapGoogle});
  final VoidCallback onTapApple;
  final VoidCallback onTapGoogle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w),
      child: Column(
        children: [
          SizedBox(height: 20.h),
          continueWithGoogle(context),
          if (Platform.isIOS) ...[SizedBox(height: 20.h), continueWithApple(context)],
        ],
      ),
    );
  }

  Widget continueWithApple(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: context.isDark
            ? const Color(0xff1B2349)
            : Colors.grey.withValues(alpha: 0.1),
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(20.r),
          side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12.h),
      ),
      onPressed: onTapApple,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ImagesConstants.appleLogo, height: 30.h, width: 30.w),
            SizedBox(width: 10.w),
            Text('متابعة باستخدام آبل', style: context.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget continueWithGoogle(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: context.isDark
            ? const Color(0xff1B2349)
            : Colors.grey.withValues(alpha: 0.1),
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(20.r),
          side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12.h),
      ),
      onPressed: onTapGoogle,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ImagesConstants.googleLogo, height: 30.h, width: 30.w),
            SizedBox(width: 10.w),
            Text("متابعة باستخدام جوجل", style: context.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  // Coming when user apple and google authentication
  InkWell circleWithBorderThirdParty({
    required String imagePath,
    required VoidCallback onTap,
    required BuildContext context,
    bool googleLogo = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(50.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(color: Colors.grey.withValues(alpha: 0.5), width: 1.w),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 37.w, maxHeight: 37.h),
          child: SvgPicture.asset(
            imagePath,
            height: 40.h,
            width: 40.w,
            colorFilter: (googleLogo == false && context.isDark)
                ? const ColorFilter.mode(AppColors.white, BlendMode.srcIn)
                : null,
          ),
        ),
      ),
    );
  }
}

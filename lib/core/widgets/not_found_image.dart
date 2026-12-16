import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import 'custom_shader_mask.dart';

class NotFoundImage extends StatelessWidget {
  const NotFoundImage({
    super.key,
    required this.imageUri,
    this.customImageBackground,
    this.heightLine,
    this.colorLine,
  });
  final String imageUri;
  final double? heightLine;
  final Color? colorLine;
  final Widget? customImageBackground;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CustomShaderMask(
          child: customImageBackground ??
              Image.asset(
                imageUri,
                height: 100.w,
                width: 100.w,
                color: AppColors.kPrimaryColor500,
              ),
        ),
        Transform.rotate(
          angle: 2.5.w,
          child: Container(
            height: heightLine ?? 180.h,
            width: 19.w,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: colorLine ?? AppColors.kPrimaryColor50, width: 6.w),
              ),
            ),
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (Rect bounds) => LinearGradient(
                colors: [
                  AppColors.secondPrimaryColor,
                  AppColors.kPrimaryColor500,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: AppColors.kPrimaryColor50, width: 10.w),
                  ),
                ),
                height: 150.h,
                width: 19.w,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/theme/app_colors.dart';

class SmallCirclesAuthBackground extends StatelessWidget {
  const SmallCirclesAuthBackground(
      {super.key, required this.child, this.imageUri, this.topViewWidget});
  final Widget child;
  final String? imageUri;
  final Widget? topViewWidget;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: context.padding.top.h,
          left: 35.w,
          child: Image.asset(
            imageUri ?? ImagesConstants.forgotPassword,
            height: 350.h,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -50.h,
          right: -90.w,
          child: CircleAvatar(
            radius: 110.r,
            backgroundColor: AppColors.kPrimaryColor.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          top: -70.h,
          left: -85.w,
          child: CircleAvatar(
            radius: 110.r,
            backgroundColor: AppColors.kPrimaryColor.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          top: -100.h,
          right: -100.w,
          child: CircleAvatar(
            radius: 110.r,
            backgroundColor: AppColors.kPrimaryColor.withValues(alpha: 0.1),
          ),
        ),
        child,
      ],
    );
  }
}

class StarIcons extends StatelessWidget {
  const StarIcons({
    super.key,
    this.color,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.iconSize,
    this.child,
  });
  final Color? color;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double? iconSize;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: child ??
          Icon(
            Icons.star,
            size: iconSize ?? 10,
            color: color ?? AppColors.kPrimaryColor.withValues(alpha: 0.5),
          ),
    );
  }
}

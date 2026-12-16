import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';
import '../theme/theme.dart';
import 'animations/scale_animation.dart';
import 'custom_shader_mask.dart';

class IconButtonGradient extends StatelessWidget {
  const IconButtonGradient({
    super.key,
    this.iconColor,
    this.iconSize,
    this.iconPadding,
    this.borderRadius,
    required this.icon,
    this.linearGradient,
    required this.onTap,
    this.backgroundColor,
    this.enableShaderMask = true,
    this.boxShape = BoxShape.circle,
    this.enableLinearGradient = true,
    this.size,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool enableLinearGradient;
  final bool enableShaderMask;
  final Gradient? linearGradient;
  final Color? backgroundColor;
  final Color? iconColor;
  final BoxShape boxShape;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? iconPadding;
  final double? iconSize;
  final Size? size;
  @override
  Widget build(BuildContext context) {
    return ScaleAnimation(
      child: SizedBox(
        height: size?.height,
        width: size?.width,
        child: InkWell(
          borderRadius: boxShape == BoxShape.circle ? BorderRadius.circular(40) : borderRadius,
          onTap: onTap,
          child: CircleAvatar(
            backgroundColor: backgroundColor ?? context.customColors!.formColor,
            child: Padding(
              padding: iconPadding ?? EdgeInsets.all(5.0.w),
              child: enableShaderMask ? CustomShaderMask(child: _icon()) : _icon(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon() {
    return Icon(
      icon,
      size: iconSize ?? defaultIconSize.w,
      color: iconColor ?? AppColors.white,
    );
  }
}

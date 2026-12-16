import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../constants/assets_constants.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';

class CustomBackIconButton extends StatelessWidget {
  const CustomBackIconButton({
    super.key,
    this.color,
    this.icon,
    this.minWidth,
    this.onPressed,
    this.iconColor,
    this.iconsSize,
    this.padding,
    this.textDirection,
    this.enableBorder = true,
  });
  final Color? color;
  final VoidCallback? onPressed;
  final TextDirection? textDirection;
  final double? minWidth;
  final IconData? icon;
  final Color? iconColor;
  final bool enableBorder;
  final double? iconsSize;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (icon != null) {
      child = Icon(
        icon,
        size: iconsSize ?? defaultIconSize.w,
        color: iconColor ?? AppColors.iconColor,
        textDirection: TextDirection.ltr,
      );
    } else {
      if (context.locale.isArabic) {
        child = RotatedBox(quarterTurns: 2, child: _backIcon());
      } else {
        child = _backIcon();
      }
    }
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      child: MaterialButton(
        color: color,
        splashColor: AppColors.emptyCardColor,
        minWidth: minWidth ?? 40.w,
        elevation: 0,
        padding: EdgeInsets.zero,
        onPressed: onPressed ?? () => Navigator.pop(context),
        shape: CircleBorder(
          side: enableBorder
              ? BorderSide(
                  width: 1.2,
                  color: AppColors.greyShadow.withValues(alpha: 0.3),
                )
              : BorderSide.none,
        ),
        child: child,
      ),
    );
  }

  SvgPicture _backIcon() {
    return SvgPicture.asset(
      ImagesConstants.arrowLeftFill,
      height: defaultIconSize.h,
      width: defaultIconSize.w,
      colorFilter: ColorFilter.mode(
        iconColor ?? AppColors.iconColor,
        BlendMode.srcIn,
      ),
    );
  }
}

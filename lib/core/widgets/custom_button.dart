import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../theme/app_colors.dart';
import 'animations/scale_animation.dart';
import 'box_decoration.dart';

enum ButtonType { normal, warning, small }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.label,
    this.shape,
    this.margin,
    this.height,
    this.border,
    this.padding,
    this.gradient,
    this.elevation,
    this.labelStyle,
    this.customLabel,
    this.shadowColor,
    this.backgroundColor,
    required this.onPressed,
    this.centerTitle = true,
    this.buttonType = ButtonType.normal,
  });
  final String? label;
  final bool centerTitle;
  final double? elevation;
  final double? height;
  final Gradient? gradient;
  final Color? shadowColor;
  final Widget? customLabel;
  final TextStyle? labelStyle;
  final OutlinedBorder? shape;
  final ButtonType buttonType;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final BoxBorder? border;
  const CustomButton.warning({
    super.key,
    this.label,
    this.shape,
    this.height,
    this.margin,
    this.border,
    this.padding,
    this.gradient,
    this.elevation,
    this.onPressed,
    this.labelStyle,
    this.shadowColor,
    this.customLabel,
    this.backgroundColor,
    this.centerTitle = true,
    this.buttonType = ButtonType.warning,
  });
  const CustomButton.small({
    super.key,
    this.label,
    this.shape,
    this.height,
    this.border,
    this.margin,
    this.padding,
    this.gradient,
    this.elevation,
    this.onPressed,
    this.labelStyle,
    this.customLabel,
    this.shadowColor,
    this.backgroundColor,
    this.centerTitle = true,
    this.buttonType = ButtonType.small,
  });

  @override
  Widget build(BuildContext context) {
    bool isSmallButton = buttonType == ButtonType.small;
    return ScaleAnimation(
      child: Container(
        height: height ?? (isSmallButton ? 40.h : 55.h),
        padding: EdgeInsets.zero,
        margin: margin,
        width: context.width,
        decoration: BoxDecoration(
          border: border,
          borderRadius: BorderRadius.circular(
            math.min(context.width.abs(), context.height.abs()) / 2.5,
          ),
          gradient: gradient ??
              (buttonType == ButtonType.warning
                  ? AppLinearGradient.errorGradient
                  : AppLinearGradient.gradientButton),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            shape: shape ?? const StadiumBorder(),
            padding: padding ?? EdgeInsets.zero,
            elevation: elevation ?? 10,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            backgroundColor: backgroundColor ?? Colors.transparent,
            shadowColor: shadowColor ?? _getShadowColor(context),
          ),
          onPressed: onPressed,
          child: _getChild(context, isSmallButton),
        ),
      ),
    );
  }

  Widget _getChild(BuildContext context, bool isSmallButton) {
    return centerTitle
        ? Center(child: _buildTitle(context, isSmallButton))
        : _buildTitle(context, isSmallButton);
  }

  Color? _getShadowColor(BuildContext context) {
    return backgroundColor != null
        ? backgroundColor?.withValues(alpha: 0.35)
        : getBackgroundColor(context).withValues(alpha: 0.35);
  }

  Color getBackgroundColor(BuildContext context) {
    return buttonType == ButtonType.warning
        ? AppColors.errorDeepColor
        : context.customColors!.primaryColor!;
  }

  Widget _buildTitle(BuildContext context, bool isSmallButton) {
    if (customLabel != null) return customLabel!;
    return Text(
      isSmallButton ? label.validate() : label.validate(),
      textAlign: TextAlign.center,
      style: labelStyle ?? context.textTheme.titleLarge?.copyWith(color: AppColors.white),
    );
  }
}

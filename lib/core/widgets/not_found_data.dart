import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_icons.dart';
import '../constants/error_messages_constants.dart';
import '../theme/app_colors.dart';
import 'custom_shader_mask.dart';

// category
class NotFoundData extends StatelessWidget {
  final String? description;
  final String? error;
  final IconData? icon;
  final Offset? offset;
  final double? radius;
  final Widget? customIcon;
  final Widget? circleWidget;
  final double? errorFontSize;
  final bool enableShaderMask;
  final double? descriptionFontSize;
  final EdgeInsetsGeometry? descriptionPadding;
  const NotFoundData({
    super.key,
    this.icon,
    this.error,
    this.offset,
    this.radius,
    this.customIcon,
    this.description,
    this.circleWidget,
    this.errorFontSize,
    this.enableShaderMask = true,
    this.descriptionFontSize,
    this.descriptionPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: offset ?? Offset.zero,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                circleWidget ??
                    CircleAvatar(
                      radius: radius ?? 70,
                      backgroundColor: AppColors.kPrimaryColor50,
                      child:
                          customIcon ??
                          (enableShaderMask
                              ? CustomShaderMask(
                                  child: Icon(
                                    getIcon(),
                                    color: AppColors.kPrimaryColor400,
                                    size: 100,
                                  ),
                                )
                              : Icon(getIcon(), color: AppColors.kPrimaryColor400, size: 100)),
                    ),
                _circle(context: context, top: 20),
                _circle(context: context, top: 0, right: 30),
                _circle(context: context, left: -20),
                _circle(context: context, right: 0, top: 100),
                _circle(context: context, right: 20, top: 120),
              ],
            ),
          ),
          if (!error.isEmptyOrNull)
            Text(
              error.validate(),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: errorFontSize ?? (context.locale.isArabic ? 25.sp : 20.sp),
                height: context.locale.isArabic ? 2 : 1.5,
              ),
            ),
          Padding(
            padding: descriptionPadding ?? EdgeInsets.zero,
            child: Text(
              description.validate(),
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: const Color(0XFF95979A).withValues(alpha: 0.9),
                fontSize: descriptionFontSize ?? (context.locale.isArabic ? 20.sp : 18.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData getIcon() {
    return icon ??
        (error == ErrorMessages.noInternetError ? Icons.wifi_off_rounded : AppIcons.noData);
  }

  Positioned _circle({
    double? top,
    double? right,
    double? left,
    double? bottom,
    required BuildContext context,
  }) {
    return Positioned(
      top: top,
      right: right,
      left: left,
      bottom: bottom,
      child: Container(
        height: 9,
        width: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(blurRadius: 8, color: context.themeData.primaryColor.withValues(alpha: 0.2)),
          ],
          gradient: LinearGradient(
            colors: [
              context.themeData.primaryColor.withValues(alpha: 0.5),
              context.themeData.primaryColor.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}

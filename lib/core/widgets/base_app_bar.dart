import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import 'animations/scale_animation.dart';
import 'back_icon_button.dart';

class BaseAppBar extends StatelessWidget
    implements PreferredSizeWidget, ObstructingPreferredSizeWidget {
  const BaseAppBar({
    super.key,
    this.title,
    this.actions,
    this.elevation,
    this.onClickBack,
    this.centerTitle,
    this.customAppBar,
    required this.size,
    this.backgroundColor,
    this.systemOverlayStyle,
    this.backIconBackgroundColor,
    this.useCustomBackIconButton = true,
  });
  final Size size;
  final Widget? title;
  final double? elevation;
  final bool? centerTitle;
  final Widget? customAppBar;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final VoidCallback? onClickBack;
  final bool? useCustomBackIconButton;
  final Color? backIconBackgroundColor;
  final SystemUiOverlayStyle? systemOverlayStyle;

  @override
  Widget build(BuildContext context) {
    if (customAppBar != null) return customAppBar!;

    return AppBar(
      title: title,
      elevation: elevation,
      systemOverlayStyle: systemOverlayStyle,
      leadingWidth: 80.w,
      leading: getLeadingIcon(context),
      actions: actions,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? context.themeData.scaffoldBackgroundColor,
      scrolledUnderElevation: 0,
    );
  }

  Widget? getLeadingIcon(BuildContext context) {
    if (useCustomBackIconButton == true) {
      return ScaleAnimation(
        child: CustomBackIconButton(
          onPressed: onClickBack,
          color:
              backIconBackgroundColor ?? (context.isDark ? context.customColors?.formColor : null),
        ),
      );
    }
    return null;
  }

  @override
  Size get preferredSize => size;

  @override
  bool shouldFullyObstruct(BuildContext context) => true;
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';
import '../theme/color_hex.dart';
import '../theme/theme.dart';
import 'box_decoration.dart';
import 'custom_clipper_widgets/home_view_clipper.dart';

class BaseAppBarClipper extends StatelessWidget {
  const BaseAppBarClipper({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: darkSystemUiOverlayStyle,
      child: ClipPath(
        clipper: HomeViewClipper(),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Container(
          decoration: BoxDecoration(
            color: context.isDark ? HexColor("#1F252B") : context.themeData.primaryColor,
            gradient: context.isDark ? AppLinearGradient.appBarClipperGradient : null,
          ),
          child: Stack(
            children: [
              Positioned(top: -50.h, right: -100.w, child: const BackgroundCircle()),
              Positioned(bottom: 0, right: -150.w, child: const BackgroundCircle()),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class BackgroundCircle extends StatelessWidget {
  const BackgroundCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 225.w,
      width: 225.w,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
    );
  }
}

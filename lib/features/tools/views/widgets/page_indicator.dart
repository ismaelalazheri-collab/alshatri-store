import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({super.key, this.length = 1, this.activeIndex = 0, this.activeColor});

  final int length;
  final int activeIndex;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    if (length > 14) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: SizedBox.fromSize(
        size: Size.fromHeight(8.w),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.smallest;
            final activeWidth = size.width * 0.5;
            final inActiveWidth = (size.width - activeWidth - (2 * length * 2)) / (length - 1);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  length,
                  (index) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      height: index == activeIndex ? 8 : 5,
                      width: index == activeIndex ? activeWidth : inActiveWidth,
                      decoration: BoxDecoration(
                        color: index == activeIndex
                            ? activeColor ?? AppColors.kPrimaryColor
                            : AppColors.grey.withValues(alpha: context.isDark ? 0.8 : 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

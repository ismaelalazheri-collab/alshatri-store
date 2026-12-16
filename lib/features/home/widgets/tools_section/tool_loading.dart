import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/shimmer.dart';

class ToolLoading extends StatelessWidget {
  const ToolLoading({super.key});

  @override
  Widget build(BuildContext context) {
    double maxHeight = 270;
    return Container(
      constraints: BoxConstraints(
        maxWidth: 190.w,
        maxHeight: maxHeight.w,
      ),
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        border: AppBorder.border(context),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomShimmer(
                height: maxHeight / 2,
                width: double.infinity,
                borderRadius: BorderRadius.circular(16.r),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),
                      CustomShimmer(
                        height: 10.h,
                        width: 120.w,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      SizedBox(height: 10.h),
                      CustomShimmer(
                        height: 10.h,
                        width: 100.w,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomShimmer(
                                height: 46.h,
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: CustomShimmer(
                                height: 46.h,
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 12.w,
            top: (maxHeight.w / 2.1).h,
            child: CustomShimmer(
              height: 45.w,
              width: 45.w,
              isCircle: true,
            ),
          ),
        ],
      ),
    );
  }
}

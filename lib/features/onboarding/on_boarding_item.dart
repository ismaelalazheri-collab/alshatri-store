import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/custom_slide_transition.dart';
import 'on_boarding_data.dart';

class OnBoardingItem extends StatelessWidget {
  final OnBoardingModel item;

  const OnBoardingItem({super.key, required this.item});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: context.padding.top + 50.h),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 12,
            child: Image.asset(
              item.image,
              height: 300.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: 40.h),
          if (item.title.isNotEmpty) ...[
            _animation(
              index: 3,
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                style: context.textTheme.titleLarge?.copyWith(
                  fontSize: 24.sp,
                  fontFamily: defaultFontFamilySemiBold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],
          _animation(
            index: 4,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                item.description,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _animation({required Widget child, required int index, double? startFromBottom}) {
    return CustomSlideTransition(
      delay: 30 * index,
      milliseconds: 400,
      startFromBottom: startFromBottom ?? 0.5,
      direction: SlideDirection.up,
      child: child,
    );
  }
}

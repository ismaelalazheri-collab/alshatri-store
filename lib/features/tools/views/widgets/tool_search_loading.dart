import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/widgets/shimmer.dart';

class ToolSearchLoading extends StatelessWidget {
  const ToolSearchLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CustomShimmer(
        isCircle: true,
        height: 50.w,
        width: 50.w,
      ),
      title: CustomShimmer(
        height: 16.h,
        width: 100.w,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          CustomShimmer(
            height: 14.h,
            width: 150.w,
          ),
        ],
      ),
      trailing: CustomShimmer(
        height: 16.h,
        width: 50.w,
      ),
    );
  }
}

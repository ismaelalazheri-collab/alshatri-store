import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/widgets/shimmer.dart';

class LoadingUsersListView extends StatelessWidget {
  const LoadingUsersListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: 8.h,
        horizontal: 16.w,
      ),
      child: Row(
        children: [
          CustomShimmer(
            isCircle: true,
            height: 50.h,
            width: 50.w,
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer(
                  height: 8.h,
                  width: 250.w,
                ),
                SizedBox(height: 8.h),
                CustomShimmer(
                  height: 8.h,
                  width: 150.w,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

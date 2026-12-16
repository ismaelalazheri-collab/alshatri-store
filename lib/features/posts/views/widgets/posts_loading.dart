import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/shimmer.dart';

class PostsLoading extends StatelessWidget {
  const PostsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderPostShimmer(context),
        _buildDescriptionShimmer(context),
        SizedBox(height: 10.h),
        _buildImageShimmer(context),
        _buildActionRowShimmer(context),
        _buildDivider(context),
      ],
    );
  }

  ColoredBox _buildDivider(BuildContext context) {
    return ColoredBox(
      color: AppColors.grey.withValues(alpha: 0.2),
      child: SizedBox(
        height: 8.h,
        width: context.width,
      ),
    );
  }

  Widget _buildImageShimmer(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 300, minWidth: context.width),
      child: CustomShimmer(
        height: 300.h,
        width: context.width,
        borderRadius: BorderRadius.circular(10.r),
      ),
    );
  }

  Widget _buildHeaderPostShimmer(BuildContext context) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2, horizontal: -2),
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
      leading: CustomShimmer(
        isCircle: true,
        height: 40.w,
        width: 40.w,
      ),
      title: CustomShimmer(
        height: 10.h,
        width: 100.w,
      ),
      subtitle: CustomShimmer(
        height: 10.h,
        width: 80.w,
      ),
      trailing: CustomShimmer(
        height: 10.h,
        width: 50.w,
      ),
    );
  }

  Widget _buildDescriptionShimmer(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomShimmer(
            height: 10.h,
            width: context.width * 0.8,
          ),
          SizedBox(height: 4.h),
          CustomShimmer(
            height: 10.h,
            width: context.width * 0.6,
          ),
          SizedBox(height: 4.h),
          CustomShimmer(
            height: 10.h,
            width: context.width * 0.4,
          ),
        ],
      ),
    );
  }

  Widget _buildActionRowShimmer(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      child: Row(
        children: [
          _buildActionButtonShimmer(text: 'معجبًا'),
          const Spacer(),
          _buildActionButtonShimmer(text: 'تواصل'),
        ],
      ),
    );
  }

  Widget _buildActionButtonShimmer({required String text}) {
    return Row(
      children: [
        CustomShimmer(
          height: 10.h,
          width: 50.w,
        ),
        SizedBox(width: 10.w),
        CustomShimmer(
          height: 24.w,
          width: 24.w,
          isCircle: true,
        ),
      ],
    );
  }
}

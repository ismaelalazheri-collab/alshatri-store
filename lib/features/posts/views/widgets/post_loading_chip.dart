import 'package:building_materials/core/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostLoadingChip extends StatelessWidget {
  const PostLoadingChip({
    super.key,
    this.width,
    this.height,
    this.margin,
    this.borderRadius,
    this.count = 1,
  });

  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final int count;

  factory PostLoadingChip.single({
    double? width,
    double? height,
    EdgeInsetsGeometry? margin,
    BorderRadiusGeometry? borderRadius,
  }) {
    return PostLoadingChip(
      width: width,
      height: height,
      margin: margin,
      borderRadius: borderRadius,
      count: 1,
    );
  }

  factory PostLoadingChip.list({
    int count = 3,
    double? width,
    double? height,
    EdgeInsetsGeometry? margin,
    BorderRadiusGeometry? borderRadius,
  }) {
    return PostLoadingChip(
      width: width,
      height: height,
      margin: margin,
      borderRadius: borderRadius,
      count: count,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (count == 1) {
      return _buildSingleChip(context);
    }
    
    return Row(
      children: List.generate(
        count,
        (index) => _buildSingleChip(context),
      ),
    );
  }

  Widget _buildSingleChip(BuildContext context) {
    return Container(
      margin: margin ?? EdgeInsets.symmetric(horizontal: 8.w),
      child: CustomShimmer(
        height: height ?? 34.h,
        width: width ?? 80.w,
        borderRadius: borderRadius ?? BorderRadius.circular(20.r),
      ),
    );
  }
}
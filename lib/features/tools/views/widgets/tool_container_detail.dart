import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/owner_details.dart';
import 'package:building_materials/core/widgets/price_rich_text.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/services/services_locator.dart';

class ContainerToolDetail extends StatelessWidget {
  const ContainerToolDetail(this.tool, {super.key});

  final ToolModel tool;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [_buildToolInfo(context), _buildCategoryInfo(context), _buildOwnerInfo(context)],
    );
  }

  Widget _buildToolInfo(BuildContext context) {
    return _buildInfoContainer(
      context,
      child: Row(
        children: [
          _buildToolImage(context),
          SizedBox(width: 15.w),
          _buildToolDetails(
            title: tool.name,
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryInfo(BuildContext context) {
    final currentUserId = getIt.get<FirebaseAuth>().currentUser?.uid;
    final isOwner = currentUserId != null && currentUserId == tool.ownerId;
    
    return _buildInfoContainer(
      context,
      child: Row(
        children: [
          _buildCategoryImage(context),
          SizedBox(width: 15.w),
          _buildToolDetails(
            title: tool.category.name,
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5.h,
              children: [
                PriceRichText(
                  price: tool.price.toString(),
                  currency: tool.currencyType.title,
                ),
                if (isOwner && tool.costPrice != null)
                  Row(
                    children: [
                      Text(
                        'سعر التكلفة: ',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondColor,
                        ),
                      ),
                      PriceRichText(
                        price: tool.costPrice!.toString(),
                        currency: tool.currencyType.title,
                      ),
                    ],
                  ),
              ],
            ),
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerInfo(BuildContext context) {
    return _buildInfoContainer(
      context,
      child: OwnerDetails(
        ownerId: tool.ownerId,
        customImage: (owner) => _buildOwnerImage(owner.profileImage, context),
      ),
    );
  }

  Widget _buildInfoContainer(BuildContext context, {required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        borderRadius: BorderRadius.circular(12.r),
        border: AppBorder.border(context),
      ),
      padding: const EdgeInsets.all(10),
      margin: EdgeInsets.only(bottom: defaultPadding.h),
      child: child,
    );
  }

  Widget _buildToolImage(BuildContext context) {
    return Container(
      width: 60.w,
      height: 60.w,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        border: AppBorder.border(context),
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.emptyCardColor,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: CacheImageWidget(
          url: tool.images.first,
          fit: BoxFit.cover,
          loadingBorderAll: 12.r,
          width: 60.w,
          height: 60.w,
        ),
      ),
    );
  }

  Widget _buildCategoryImage(BuildContext context) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        border: AppBorder.border(context),
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.emptyCardColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CacheImageWidget(
          url: tool.category.image,
          width: 60.w,
          fit: BoxFit.cover,
          // color: context.customColors?.dividerColor,
        ),
      ),
    );
  }

  Widget _buildToolDetails({
    required String title,
    Widget? subtitle,
    required BuildContext context,
  }) {
    return Expanded(
      child: Column(
        spacing: 5.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textTheme.titleMedium),
          subtitle ?? const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildOwnerImage(String imageUrl, BuildContext context) {
    return Container(
      width: 60.w,
      height: 60.w,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        border: AppBorder.border(context),
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.emptyCardColor,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: CacheImageWidget(
          loadingBorderAll: 12.r,
          url: imageUrl,
          width: 60.w,
          height: 60.w,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

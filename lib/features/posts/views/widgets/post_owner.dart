import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/assets_constants.dart';
import '../../../../core/services/launch_uri.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cache_image.dart';
import '../../../../core/widgets/custom_shader_mask.dart';
import '../../../../core/widgets/owner_details.dart';
import '../../../../core/widgets/shimmer.dart';

class PostOwner extends StatelessWidget {
  const PostOwner({super.key, required this.owner});
  final OwnerModel owner;
  @override
  Widget build(BuildContext context) {
    return _buildAdminContent(context, owner);
  }

  Container _buildAdminContent(BuildContext context, OwnerModel user) {
    return _buildDetailsContainer(
      context,
      child: SingleChildScrollView(
        child: Column(
          spacing: 3.h,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (user.profileImage.isEmptyOrNull)
              DecoratedBox(
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: Image.asset(
                  ImagesConstants.profile,
                  height: 150.w,
                  width: 150.w,
                  fit: BoxFit.cover,
                ),
              )
            else
              CacheImageWidget(
                url: user.profileImage,
                isCircleShimmer: true,
                shapeCircle: true,
                fit: BoxFit.cover,
                height: 150.w,
                width: 150.w,
              ),
            _buildActionButtons(user),
            Text(
              user.name.getFirstAndSecondName(countTack: 1).validate(),
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge,
            ),
            Text(
              formatPhoneNumber(user.phoneNumber.validate()),
              style: context.textTheme.bodyMedium,
            ),
            Text(
              user.email,
              style: context.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Container _buildDetailsContainer(BuildContext context, {required Widget child}) {
    return Container(
      width: 250.w,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        color: context.themeData.cardColor,
      ),
      child: child,
    );
  }

  SingleChildScrollView _buildActionButtons(OwnerModel user) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildActionButton(
            AppIcons.callFill,
            () => LaunchUri().makePhoneCall(user.phoneNumber.validate()),
          ),
          _buildActionButton(
            AppIcons.messageSMSFill,
            () => LaunchUri().sendSMS(user.phoneNumber.validate()),
          ),
        ],
      ),
    );
  }

  IconButton _buildActionButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.kPrimaryColor50,
      ),
      onPressed: onPressed,
      icon: CustomShaderMask(
        child: Icon(
          icon,
          color: AppColors.kPrimaryColor,
          size: defaultIconSize.w,
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }

  String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmptyOrNull) return 'لم تقم بإضافة رقم الهاتف.';
    final parts = phoneNumber.split('-');
    return '${parts.first}-${parts.last.formatNumberWithSlash()}';
  }
}

class LoadingAdminDetails extends StatelessWidget {
  const LoadingAdminDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildDetailsContainer(
      context,
      child: SingleChildScrollView(
        child: Column(
          spacing: 15.h,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomShimmer(height: 150.w, width: 150.w, isCircle: true),
            _buildActionButtons(),
            CustomShimmer(height: 8.h, width: 200.w),
            CustomShimmer(height: 8.h, width: 250.w),
            CustomShimmer(height: 8.h, width: 150.w),
          ],
        ),
      ),
    );
  }

  Container _buildDetailsContainer(BuildContext context, {required Widget child}) {
    return Container(
      width: 250.w,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        color: context.themeData.cardColor,
      ),
      child: child,
    );
  }

  SingleChildScrollView _buildActionButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 10.w,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomShimmer(
            height: 40.w,
            width: 40.w,
            isCircle: true,
          ),
          CustomShimmer(
            height: 40.w,
            width: 40.w,
            isCircle: true,
          ),
        ],
      ),
    );
  }
}

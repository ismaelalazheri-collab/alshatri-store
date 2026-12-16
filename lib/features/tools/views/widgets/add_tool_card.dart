import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/custom_shader_mask.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/router/routes_constants.dart';
import '../../../home/cubit/home_cubit.dart';
import '../tool_add_or_update_view.dart';

class AddToolCard extends StatelessWidget {
  const AddToolCard({super.key});

  @override
  Widget build(BuildContext context) {
    const double maxHeight = 260;

    return Container(
      constraints: BoxConstraints(maxWidth: 180.w, maxHeight: maxHeight.w),
      padding: EdgeInsets.all(8.r),
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        border: AppBorder.border(context),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.w),
            child: _buildAddImageContainer(context),
          ),
          const Spacer(),
          if (context.read<HomeCubit>().isAdmin) _buildAddToolButton(context),
          SizedBox(height: defaultPadding.h),
        ],
      ),
    );
  }

  Padding _buildAddToolButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: defaultPadding.h),
      child: ScaleAnimation(
        child: TextButton(
          style: TextButton.styleFrom(
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
            backgroundColor: AppColors.secondColor,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          ),
          onPressed: () {
            if (context.read<HomeCubit>().isAdmin) {
              Navigator.pushNamed(
                context,
                AppRoutesConstants.addOrUpdateToolView,
                arguments: AddOrUpdateToolViewParameters(tool: null, imageUrl: null),
              );
            }
          },
          child: Text(
            'إضافة إداة',
            style: context.textTheme.titleMedium?.copyWith(color: AppColors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildAddImageContainer(BuildContext context) {
    return DottedBorder(
      borderType: BorderType.RRect,
      strokeWidth: 1.5,
      dashPattern: const [5],
      radius: Radius.circular(15.r),
      padding: EdgeInsets.zero,
      color: context.isDark
          ? context.customColors!.blackAndWhite!.withValues(alpha: 0.7)
          : AppColors.grey.withValues(alpha: 0.5),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: Container(
          height: 150.w,
          width: context.width,
          decoration: BoxDecoration(
            color: AppColors.emptyCardColor,
            borderRadius: BorderRadius.circular(18.w),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomShaderMask(
                iconGradient: AppLinearGradient.iconGradient,
                child: Icon(
                  Icons.construction_rounded,
                  size: 40.sp,
                  color: context.themeData.primaryColor,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 24.h, right: 20, left: 20.w),
                child: Text(
                  'لم تقم بإضافة أدوات بعد',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0XFF95979A),
                    fontSize: 16.sp,
                    fontFamily: defaultFontFamilyMedium,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/not_found_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/assets_constants.dart';
import '../../../../core/router/routes_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/box_decoration.dart';
import '../../../home/cubit/home_cubit.dart';

class PostsCardEmpty extends StatelessWidget {
  const PostsCardEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180.w,
      width: context.width,
      margin: EdgeInsets.symmetric(horizontal: defaultPadding.w),
      padding: EdgeInsets.all(defaultPadding.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: context.isDark ? context.themeData.cardColor : AppColors.emptyCardColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('لا توجد عروض', style: context.textTheme.titleLarge),
                  SizedBox(height: 10.h),
                  Text(
                    context.read<HomeCubit>().isAdmin
                        ? 'يبدو انك لم تقم بعد بإضافة عروض  \n يمكنك إضافة عروض من الزر ادناة  .'
                        : "لا يوجد عروض بعد حالياً ، عند توفر العروض سيتم \n عرضها هنا",
                    maxLines: 2,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.textTheme.bodySmall?.color,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 15.h),
                  if (context.read<HomeCubit>().isAdmin)
                    Container(
                      height: 30.h,
                      padding: EdgeInsets.zero,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        gradient: AppLinearGradient.gradientButton,
                      ),
                      child: TextButton(
                        style: ButtonStyle(
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          elevation: const WidgetStatePropertyAll(10),
                          shadowColor: WidgetStatePropertyAll(
                            AppColors.secondPrimaryColor.withValues(alpha: 0.6),
                          ),
                          visualDensity: const VisualDensity(vertical: -4, horizontal: 2),
                          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                          overlayColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.2)),
                          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
                        ),
                        onPressed: () {
                          if (context.read<HomeCubit>().isAdmin) {
                            Navigator.pushNamed(context, AppRoutesConstants.addOrUpdatePostView);
                          }
                        },
                        child: Text(
                          'إضافة عروض',
                          style: context.textTheme.titleSmall?.copyWith(color: AppColors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          NotFoundImage(
            imageUri: '',
            heightLine: 120.h,
            customImageBackground: SvgPicture.asset(
              ImagesConstants.postsFill,
              height: 100.h,
              width: 100.w,
            ),
          ),
        ],
      ),
    );
  }
}

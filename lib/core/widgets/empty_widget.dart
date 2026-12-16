import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';

import '../../features/auth/data/models/user_model.dart';
import '../constants/assets_constants.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';
import 'animations/scale_animation.dart';
import 'not_found_data.dart';
// isBestSeller
class EmptyWidget extends StatelessWidget {
  const EmptyWidget({
    super.key,
    required this.onPressed,
    required this.titleButton,
    required this.titleEmpty,
    required this.descriptionEmpty,
  });
  final VoidCallback onPressed;
  final String titleButton;
  final String titleEmpty;
  final String descriptionEmpty;
  @override
  Widget build(BuildContext context) {
    bool isAdmin = getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager;
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          NotFoundData(
            radius: 100.r,
            offset: Offset(0, -20.h),
            error: titleEmpty,
            description: isAdmin ? descriptionEmpty : null,
            customIcon: SvgPicture.asset(
              ImagesConstants.noResults,
              height: 150.h,
              width: 150.w,
            ),
          ),
          if (isAdmin)
            Padding(
              padding: EdgeInsets.only(top: defaultPadding.h),
              child: ScaleAnimation(
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    backgroundColor: AppColors.secondColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 25.h,
                    ),
                    visualDensity: const VisualDensity(
                      horizontal: -4,
                      vertical: -4,
                    ),
                  ),
                  onPressed: onPressed,
                  child: Text(
                    titleButton,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}

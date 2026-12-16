import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';

class ShowMoreWidget extends StatelessWidget {
  const ShowMoreWidget({
    super.key,
    required this.title,
    required this.onTap,
    required this.isAdmin,
    required this.subtitle,
  });
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final bool isAdmin;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: context.textTheme.titleLarge),
        InkWell(
          onTap: onTap,
          child: Row(
            children: [
              Text(
                subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.themeData.primaryColor,
                ),
              ),
              SizedBox(width: isAdmin ? 5.w : 1.w),
              RotatedBox(
                quarterTurns: context.locale.isArabic ? 0 : 2,
                child: isAdmin
                    ? Icon(
                        AppIcons.addCircle,
                        size: defaultIconSize.w - 5,
                        color: context.themeData.primaryColor,
                      )
                    : SvgPicture.asset(
                        width: defaultIconSize.w - 4,
                        ImagesConstants.customArrowLeft,
                        colorFilter: ColorFilter.mode(
                          context.themeData.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

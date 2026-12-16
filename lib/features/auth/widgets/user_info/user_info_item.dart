import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/theme.dart';

import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../blocs/user_cubit/user_cubit.dart';

class UserInfoItem extends StatelessWidget {
  const UserInfoItem({super.key, required this.parameters});

  final UserInfoItemModel parameters;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: context.read<UserCubit>().scrollController,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: defaultPadding.h * 2),
          AspectRatio(
            aspectRatio: 16 / 6,
            child: Image.asset(
              ImagesConstants.logo,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: defaultPadding.h * 1),
          Text(
            parameters.title,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium?.copyWith(
              color: context.isDark ? AppColors.white : AppColors.black,
              fontSize: 26.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            parameters.description,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge,
          ),
          if (parameters.moreDetails != null)
            Text(
              parameters.moreDetails.validate(),
              textDirection: TextDirection.ltr,
              style: context.textTheme.titleSmall?.copyWith(
                fontSize: 18,
                height: 1.7,
                fontWeight: FontWeight.bold,
                color: context.themeData.primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          SizedBox(height: 30.h),
          parameters.child,
          SizedBox(height: defaultPadding.h * 1),
        ],
      ),
    );
  }
}

class UserInfoItemModel {
  final Widget child;
  final String title;
  final String description;
  final String? moreDetails;

  const UserInfoItemModel({
    required this.child,
    required this.title,
    required this.description,
    this.moreDetails,
  });
}

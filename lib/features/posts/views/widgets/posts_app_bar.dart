import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/core/widgets/base_app_bar_clipper.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/widgets/back_icon_button.dart';
import '../../cubit/posts_cubit.dart';
import 'post_filter_bottom_sheet.dart';

class PostsAppBar extends StatelessWidget {
  const PostsAppBar({super.key});

  static final Debouncer _debouncer = Debouncer(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    return BaseAppBarClipper(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              _buildSearchAndActionsRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndActionsRow(BuildContext context) {
    return SizedBox(
      height: 50.h,
      child: Row(
        children: [
          CustomBackIconButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            color: AppColors.white,
          ),
          Expanded(
            child: CustomTextFormField(
              controller: context.read<PostsCubit>().searchController,
              borderRadius: BorderRadius.circular(defaultBorderRadius.r),
              textInputAction: TextInputAction.done,
              prefixIcon: Icon(
                AppIcons.search,
                color: context.textTheme.bodySmall?.color,
                size: defaultIconSize + 5.w,
              ),
              hintText: 'البحث بالإسم',
              fillColor: context.customColors?.backgroundTextField,
              maxLength: 20,
              onChanged: (String value) {
                _debouncer.run(() {
                  context.read<PostsCubit>().setState();
                });
              },
              // padding: EdgeInsets.symmetric(horizontal: 15.w),
            ),
          ),
          SizedBox(width: 10.w),
          _buildActionButton(
            context: context,
            icon: AppIcons.sort,
            onPressed: () {
              PostFilterBottomSheet().filterBottomSheet(
                filterContext: context,
                postsCubit: context.read<PostsCubit>(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ScaleAnimation(
      child: ConstrainedBox(
        constraints: BoxConstraints.tight(Size(45.w, 48.w)),
        child: AspectRatio(
          aspectRatio: 1.9 / 2,
          child: RawMaterialButton(
            onPressed: onPressed,
            elevation: 0,
            visualDensity: const VisualDensity(vertical: -4, horizontal: -4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            fillColor: context.customColors?.backgroundTextField,
            child: SvgPicture.asset(
              ImagesConstants.flitter,
              colorFilter: ColorFilter.mode(context.textTheme.bodySmall!.color!, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}

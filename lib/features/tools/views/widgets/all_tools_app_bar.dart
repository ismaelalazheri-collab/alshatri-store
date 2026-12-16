import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animations/scale_animation.dart';
import '../../../../core/widgets/back_icon_button.dart';
import '../../../../core/widgets/base_app_bar_clipper.dart';
import '../../cubit/tools_cubit.dart';
import 'tool_filter_bottom_sheet.dart';
import 'tool_search_from_field.dart';

class AllToolsAppBar extends StatelessWidget {
  const AllToolsAppBar({super.key, required this.searchController});

  final SearchController searchController;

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
          // _buildBackButton(context),
          SizedBox(width: 10.w),
          Expanded(
            child: ToolSearchFromField(
              toolsCubit: context.read<ToolsCubit>(),
              searchController: searchController,
            ),
          ),
          SizedBox(width: 10.w),
          _buildActionButton(
            context: context,
            icon: AppIcons.sort,
            child: SvgPicture.asset(
              ImagesConstants.flitter,
              colorFilter: ColorFilter.mode(context.textTheme.bodySmall!.color!, BlendMode.srcIn),
            ),
            onPressed: () {
              ToolFilterBottomSheet().filterBottomSheet(
                toolsCubit: context.read<ToolsCubit>(),
                filterContext: context,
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
    Widget? child,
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
            child:
                child ??
                Icon(icon, size: defaultIconSize, color: context.textTheme.bodySmall?.color),
          ),
        ),
      ),
    );
  }
}

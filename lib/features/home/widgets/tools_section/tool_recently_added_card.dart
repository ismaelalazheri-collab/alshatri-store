import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_manager.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_action_buttons.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_image_and_price.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../tools/cubit/tools_cubit.dart';
import '../../../tools/views/tool_details_view.dart';

class ToolRecentlyAddedCard extends StatelessWidget {
  const ToolRecentlyAddedCard({
    super.key,
    required this.buildingTool,
    required this.index,
    required this.isBestSellerTools,
    required this.enableHeroAnimation,
  });
  final List<ToolModel> buildingTool;
  final int index;
  final bool isBestSellerTools;
  final bool enableHeroAnimation;
  @override
  Widget build(BuildContext context) {
    double maxHeight = 270.w;
    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: () {
        pushFadeInRoute(
          context,
          pageBuilder: (_, animation, __) => BlocProvider.value(
            value: context.read<ToolsCubit>(),
            child: ToolDetailsView(
              initialIndex: index,
              pageTransitionAnimation: animation,
              tools: buildingTool,
            ),
          ),
        );
      },
      child: Container(
        constraints: BoxConstraints(maxWidth: 190.w, maxHeight: maxHeight),
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          color: context.isDark ? null : context.themeData.cardColor,
          gradient: context.isDark ? AppLinearGradient.newGradient : null,
          border: AppBorder.border(context),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ToolImageAndPrice(
                  enableHeroAnimation: enableHeroAnimation,
                  buildingTool: buildingTool[index],
                  maxHeight: maxHeight,
                  tagHero: isBestSellerTools
                      ? 'image_${buildingTool[index].id}'
                      : 'BestSellerTools${buildingTool[index].id}',
                ),
                _buildBodyContentTool(context),
              ],
            ),
            // _ownerImage(maxHeight, context),
          ],
        ),
      ),
    );
  }

  Padding _buildBodyContentTool(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5.h),
          Text(
            buildingTool[index].name,
            style: context.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 10.h),
          Text(
            buildingTool[index].location,
            style: context.textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          SizedBox(height: 8.h),
          ToolAddToCartButton(
            tool: buildingTool[index],
            tools: buildingTool,
            toolIndex: index,
          ),
        ],
      ),
    );
  }
}

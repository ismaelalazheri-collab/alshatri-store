import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/price_rich_text.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_image.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';

class ToolImageAndPrice extends StatelessWidget {
  const ToolImageAndPrice({
    super.key,
    required this.buildingTool,
    required this.maxHeight,
    required this.tagHero,
    required this.enableHeroAnimation,
  });

  final ToolModel buildingTool;
  final double maxHeight;
  final String tagHero;
  final bool enableHeroAnimation;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ToolImage(buildingTool: buildingTool, tagHero: tagHero, enableHeroAnimation: enableHeroAnimation),
          ),
          _buildPrice(context),
        ],
      ),
    );
  }

  Widget _buildPrice(BuildContext context) {
    return Positioned(
      right: 12.w,
      top: 12.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: ColoredBox(
          color: AppColors.secondColor,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
            child: PriceRichText(
              defaultColor: false,
              price: buildingTool.price.toString(),
              currency: buildingTool.currencyType.hint,
            ),
          ),
        ),
      ),
    );
  }
}

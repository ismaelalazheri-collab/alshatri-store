import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/material_indicator.dart';
import '../../../category/data/category_model.dart';

class ToolTabBar extends StatelessWidget {
  const ToolTabBar({super.key, required this.tabController, required this.categories});
  final TabController tabController;
  final List<CategoryModel> categories;
  // static final List<String> departmentsTitles =
  //     ToolCategory.values.map((data) => data.title).toList();

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: tabController,
      indicatorColor: AppColors.kPrimaryColor,
      indicatorSize: TabBarIndicatorSize.tab,
      isScrollable: true,
      indicatorWeight: 0,
      textScaler: const TextScaler.linear(1),
      labelPadding: EdgeInsets.symmetric(horizontal: 13.w),
      labelColor: context.themeData.primaryColor,
      labelStyle: context.textTheme.titleMedium,
      unselectedLabelStyle: context.textTheme.titleMedium?.copyWith(
        color: context.textTheme.bodySmall?.color,
      ),
      indicatorPadding: EdgeInsets.zero,
      dividerHeight: 0,
      tabAlignment: TabAlignment.center,
      padding: EdgeInsets.zero,
      indicator: MaterialIndicator(
        color: context.themeData.primaryColor,
        bottomLeftRadius: 0,
        bottomRightRadius: 0,
        topLeftRadius: 40.r,
        topRightRadius: 40.r,
        horizontalPadding: 10.w,
        height: 3,
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      tabs: _buildTabBarItems(context),
    );
  }

  List<Widget> _buildTabBarItems(BuildContext context) {
    return List.generate(categories.length, (index) {
      return Tab(child: Text(categories[index].name));
    });
  }
}

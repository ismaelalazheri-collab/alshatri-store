import 'package:badges/badges.dart' as badges;
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/material_indicator.dart';
import '../cubit/home_cubit.dart';

class NavigationBarContent extends StatelessWidget {
  const NavigationBarContent({super.key, required this.tabController});
  final TabController tabController;
  static const List<String> _icons = [
    ImagesConstants.home,
    ImagesConstants.categories,
    ImagesConstants.cart,
    ImagesConstants.posts,
    ImagesConstants.settings,
  ];
  static const List<String> _iconsFill = [
    ImagesConstants.homeFill,
    ImagesConstants.categoriesFill,
    ImagesConstants.cartFill,
    ImagesConstants.postsFill,
    ImagesConstants.settingsFill,
  ];

  static const List<String> _labels = ['الرئيسية', 'الاقسام', 'السلة', 'طلباتي', 'الإعدادات'];
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: context.isDark ? homeDarkSystemUiOverlayStyle : homeLightSystemUiOverlayStyle,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: context.isDark ? AppLinearGradient.newGradient : null),
        child: BottomAppBar(
          height: 85.h,
          padding: EdgeInsets.zero,
          elevation: 0,
          notchMargin: 0,
          color: context.isDark ? Colors.transparent : context.themeData.cardColor,
          child: BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (previous, current) => current is OnSelectIndexState,
            builder: (context, state) {
              HomeCubit homeCubit = BlocProvider.of<HomeCubit>(context);
              return TabBar(
                controller: tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                labelPadding: EdgeInsets.zero,
                indicatorWeight: 0,
                indicatorPadding: EdgeInsets.zero,
                dividerHeight: 0,
                padding: EdgeInsets.zero,
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                onTap: (index) {
                  homeCubit.onSelectedIndex(index);
                  tabController.index = index;
                },
                tabs: _buildTabs(homeCubit.selectedIndex, context),
                labelStyle: context.textTheme.bodyMedium?.copyWith(locale: context.locale),
                unselectedLabelColor: context.isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                labelColor: context.customColors?.primaryColor,
                unselectedLabelStyle: context.textTheme.bodyMedium?.copyWith(
                  locale: context.locale,
                ),
                indicatorColor: AppColors.kPrimaryColor,
                indicator: MaterialIndicator(
                  color: AppColors.kPrimaryColor,
                  tabPosition: TabPosition.top,
                  bottomLeftRadius: 30,
                  bottomRightRadius: 30,
                  horizontalPadding: context.width * 0.077,
                  height: context.height * 0.012,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTabs(int selectedIndex, BuildContext context) {
    final cartCubit = context.read<CartCubit>();
    return List<Widget>.generate(_icons.length, (index) {
      bool isSelected = selectedIndex == index;
      String imageUri = isSelected ? _iconsFill[index] : _icons[index];
      Color color = isSelected
          ? context.customColors!.primaryColor!
          : context.isDark
          ? Colors.grey.shade600
          : Colors.grey.shade500;
      return BlocBuilder<CartCubit, CartState>(
        buildWhen: (previous, current) => current is OnAddOrderState,
        builder: (context, state) {
          return Tab(
            height: 72.0.w,
            iconMargin: EdgeInsets.zero,
            icon: AspectRatio(
              aspectRatio: 16 / 4.2,
              child: index == 2
                  ? badges.Badge(
                      position: badges.BadgePosition.topEnd(top: -5.w, end: 22.w),
                      badgeStyle: _badgeStyle(),
                      showBadge: cartCubit.orders.isEmpty ? false : true,
                      badgeContent: Text(
                        cartCubit.orders.length.toString(),
                        style: TextStyle(fontSize: 10.w, color: Colors.white),
                      ),
                      child: Center(
                        child: _buildSvgImage(color, imageUri),
                        //  Icon(FluentIcons.heart_20_regular, size: 25.w, color: AppColors.white),
                      ),
                    )
                  : _buildSvgImage(color, imageUri),
            ),
            text: _labels[index],
          );
        },
      );
    });
  }

  badges.BadgeStyle _badgeStyle() {
    return badges.BadgeStyle(
      shape: badges.BadgeShape.circle,
      badgeColor: const Color(0xFFEA5925),
      borderRadius: BorderRadius.circular(10.r),
      padding: EdgeInsets.all(4.r),
    );
  }

  SvgPicture _buildSvgImage(Color color, String imageUri) {
    return SvgPicture.asset(imageUri, colorFilter: ColorFilter.mode(color, BlendMode.srcIn));
  }
}

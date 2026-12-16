import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/not_found_data.dart';
import '../../category/cubit/category_cubit.dart';
import '../../category/data/category_model.dart';
import '../../category/views/subcategories_view.dart';

class HomeTabBarSection extends StatefulWidget {
  const HomeTabBarSection({super.key});

  @override
  State<HomeTabBarSection> createState() => _HomeTabBarSectionState();
}

class _HomeTabBarSectionState extends State<HomeTabBarSection> {
  final GlobalKey _textKey = GlobalKey();
  double? _textWidth;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_textKey.currentContext != null && _textWidth == null) {
        final box = _textKey.currentContext!.findRenderObject() as RenderBox?;
        if (box != null) {
          setState(() {
            _textWidth = box.size.width;
          });
        }
      }
    });

    return FractionallySizedBox(
      widthFactor: 1.2,
      child: Padding(
        padding: EdgeInsets.only(right: 40.w),
        child: SizedBox(
          height: 35.h,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الرئيسية', key: _textKey, style: context.textTheme.titleMedium),
                  Flexible(child: SizedBox(height: 3.h)),
                  if (_textWidth != null)
                    Container(
                      width: _textWidth! + 2.w,
                      height: 2.h,
                      color: context.customColors?.primaryColor,
                    ),
                ],
              ),
              SizedBox(width: 10.w),
              const Expanded(child: ListTabBarItems()),
            ],
          ),
        ),
      ),
    );
  }
}

class ListTabBarItems extends StatelessWidget {
  const ListTabBarItems({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is GetCategoryErrorState,
      builder: (context, state) {
        if (state is GetCategorySuccessState) {
          return _buildBodyContent(state.categories);
        } else if (state is GetCategoryLoadingState) {
          return _loadingWidget();
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _loadingWidget() {
    const shimmerWidths = [80.0, 60.0, 70.0, 55.0, 90.0, 65.0];
    return SizedBox(
      height: 20.h,
      child: ListView.builder(
        padding: EdgeInsets.only(left: defaultPadding.w),
        itemCount: shimmerWidths.length,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: CustomShimmer(
            height: 14.h,
            width: shimmerWidths[index].w,
            borderRadius: BorderRadius.circular(7.r),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent(List<CategoryModel> categories) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView.builder(
      padding: EdgeInsets.only(left: defaultPadding.w),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: categories.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutesConstants.allToolsView,
                );
              },
              child: Text('جميع المنتجات', style: context.textTheme.bodyMedium),
            ),
          );
        }
        final category = categories[index - 1];
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SubcategoriesView(parentCategory: category),
                ),
              );
            },
            child: Text(category.name, style: context.textTheme.bodyMedium),
          ),
        );
      },
    );
  }
}

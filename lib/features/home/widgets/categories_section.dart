import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/not_found_data.dart';
import '../../category/cubit/category_cubit.dart';
import '../../category/data/category_model.dart';

class CategoriesSection extends StatefulWidget {
  const CategoriesSection({super.key});

  @override
  State<CategoriesSection> createState() => _CategoriesSectionState();
}

class _CategoriesSectionState extends State<CategoriesSection> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((callback) {
      context.read<CategoryCubit>().getAllCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is GetCategoryErrorState,
      builder: (context, state) {
        if (state is GetCategorySuccessState) {
          final categories = state.categories;
          return SizedBox(
            height: 180.w,
            width: double.infinity,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: 130.w,
                  child: InkWell(
                    onTap: () {
                      context.read<HomeCubit>()
                        ..selectedDepartmentIndex.value = index
                        ..goToToolView();
                    },
                    borderRadius: BorderRadius.circular(16.r),
                    child: _buildCategoryCard(context, index, categories[index]),
                  ),
                );
              },
            ),
          );
        } else if (state is GetCategoryLoadingState) {
          return const CircularProgressIndicator.adaptive();
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCategoryCard(BuildContext context, int index, CategoryModel info) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: AppBorder.border(context),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IntrinsicHeight(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  height: 60.w,
                  width: 60.w,
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: CacheImageWidget(url: info.image, fit: BoxFit.cover),
                ),
                SizedBox(height: 10.h),
                Text(
                  info.name,
                  // "${info.name.split(' ').first}\n${info.name.split(' ').skip(1).join(' ')}",
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: AppColors.primaries[index % AppColors.primaries.length],
                  ),
                  // overflow: TextOverflow.ellipsis,
                  // softWrap: false,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: -30,
            right: -10,
            height: 50.h,
            width: 50.w,
            child: Container(
              height: 100.h,
              width: 100.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaries[index % AppColors.primaries.length].withValues(alpha: 0.1),
                    AppColors.primaries[index % AppColors.primaries.length].withValues(alpha: 0.2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

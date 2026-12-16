import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animations/scale_animation.dart';
import '../../../../core/widgets/not_found_data.dart';
import '../../../category/cubit/category_cubit.dart';
import '../../../category/data/category_model.dart';
import 'post_loading_chip.dart';

class PostFlitterByCategoryType extends StatefulWidget {
  const PostFlitterByCategoryType({super.key});

  @override
  State<PostFlitterByCategoryType> createState() => _PostFlitterByCategoryTypeState();
}

class _PostFlitterByCategoryTypeState extends State<PostFlitterByCategoryType> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(-1);
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((callback) {
      context.read<CategoryCubit>().getAllCategories();
    });
  }

  @override
  void dispose() {
    _selectedIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: BlocBuilder<CategoryCubit, CategoryState>(
        buildWhen: (previous, current) =>
            current is GetCategoryLoadingState ||
            current is GetCategorySuccessState ||
            current is GetCategoryErrorState,
        builder: (context, state) {
          if (state is GetCategorySuccessState) {
            return _buildBodyContent(state.categories);
          } else if (state is GetCategoryLoadingState) {
            return const PostLoadingChip(count: 5);
          } else if (state is GetCategoryErrorState) {
            return NotFoundData(error: state.error);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  ValueListenableBuilder<int> _buildBodyContent(List<CategoryModel> categories) {
    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, selectedIndex, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildChip(
              context: context,
              label: 'الكل',
              index: 0,
              isSelected: selectedIndex < 0,
              onPressed: () => _onSelectedAll(context, categories),
            ),
            ...List.generate(categories.length, (index) {
              final category = categories[index];
              final isSelected = selectedIndex == index + 1;

              return _buildChip(
                context: context,
                label: category.name,
                index: index + 1,
                isSelected: isSelected,
                onPressed: () => _onSelectedCategory(index, context, category),
              );
            }),
          ],
        );
      },
    );
  }

  void _onSelectedAll(BuildContext context, List<CategoryModel> posts) {
    context.read<PostsCubit>().filterByCategoryType(posts[0], true);
    _selectedIndex.value = -1;
  }

  void _onSelectedCategory(int index, BuildContext context, CategoryModel category) {
    final isAlreadySelected = _selectedIndex.value == index + 1;
    context.read<PostsCubit>().filterByCategoryType(category, isAlreadySelected);
    _selectedIndex.value = isAlreadySelected ? -1 : index + 1;
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required int index,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    final baseColor = isSelected
        ? AppColors.kPrimaryColor500
        : AppColors.kPrimaryColor500.withValues(alpha: 0.01);
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(begin: baseColor, end: baseColor),
      duration: const Duration(milliseconds: 300),
      builder: (context, color, child) {
        return ScaleAnimation(
          child: GestureDetector(
            onTap: onPressed,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withValues(alpha: 0.25), width: 1.2),
                borderRadius: BorderRadius.circular(20.r),
                color: color,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 6.h),
                child: Text(
                  label,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: isSelected ? AppColors.white : null,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

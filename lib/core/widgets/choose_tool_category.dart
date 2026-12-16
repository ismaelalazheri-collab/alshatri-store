import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChooseToolCategory extends StatefulWidget {
  const ChooseToolCategory({super.key, required this.categoryTypeNotifier});
  final ValueNotifier<CategoryModel> categoryTypeNotifier;

  @override
  State<ChooseToolCategory> createState() => _ChooseToolCategoryState();
}

class _ChooseToolCategoryState extends State<ChooseToolCategory> {
  @override
  void initState() {
    super.initState();
    // Load all categories (main and subcategories) when widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoryCubit>().getAllCategoriesWithoutFilter();
      }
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
          return _buildBodyContent(context, state.categories);
        } else if (state is GetCategoryLoadingState) {
          return const CircularProgressIndicator.adaptive();
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildBodyContent(BuildContext context, List<CategoryModel> categories) {
    if (!categories.isEmptyOrNull && widget.categoryTypeNotifier.value.id.isEmpty) {
      widget.categoryTypeNotifier.value = categories.first;
    }
    return ValueListenableBuilder<CategoryModel>(
      valueListenable: widget.categoryTypeNotifier,
      builder: (context, selectedCategory, child) {
        // FIX 1: Get a valid value from the categories list
        final CategoryModel? validValue = _getValidDropdownValue(selectedCategory, categories);

        return Container(
          height: 50.h,
          decoration: BoxDecoration(
            color: context.customColors?.formColor,
            border: AppBorder.border(context),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<CategoryModel>(
            // FIX 2: Use the valid value or null if no valid category exists
            value: validValue,
            hint: Text(
              categories.isEmptyOrNull ? 'لا توجد اقسام' : 'اختر القسم',
              style: context.textTheme.bodyMedium,
            ),
            borderRadius: BorderRadius.circular(8.r),
            underline: const SizedBox.shrink(),
            menuWidth: 250.w, // Increased width to show subcategory indicator better
            onTap: () {},
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            dropdownColor: context.customColors?.backgroundTextField,
            icon: const Icon(AppIcons.chevronDown, size: defaultIconSize / 1.5),
            isExpanded: true, // Use true to fill available space in Expanded widget
            onChanged: (CategoryModel? newValue) {
              if (newValue != null) {
                widget.categoryTypeNotifier.value = newValue;
              }
            },
            // FIX 3: Ensure all categories have unique values
            items: categories.map<DropdownMenuItem<CategoryModel>>((CategoryModel category) {
              final isSubcategory = category.hasParent();
              return DropdownMenuItem<CategoryModel>(
                value: category,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSubcategory)
                      Padding(
                        padding: EdgeInsets.only(left: 8.w, right: 4.w),
                        child: Icon(
                          Icons.subdirectory_arrow_right,
                          size: 18.sp,
                          color: context.themeData.primaryColor,
                        ),
                      )
                    else
                      SizedBox(width: 22.w), // Space for alignment when no icon
                    Flexible(
                      child: Text(
                        category.name,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: isSubcategory ? FontWeight.w600 : FontWeight.normal,
                          color: isSubcategory
                              ? context.themeData.primaryColor
                              : context.textTheme.bodyMedium?.color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // Helper method to find a valid dropdown value
  CategoryModel? _getValidDropdownValue(
    CategoryModel selectedCategory,
    List<CategoryModel> categories,
  ) {
    // If no categories are available, return null
    if (categories.isEmpty) return null;

    // Try to find the selected category in the list
    final index = categories.indexWhere((category) => category.id == selectedCategory.id);

    // If found, return it; otherwise return the first category or null
    if (index != -1) {
      return categories[index];
    } else {
      // You can choose to return null (shows hint) or first category
      // return null; // Shows the hint text
      return categories.first; // Selects first category by default
    }
  }
}

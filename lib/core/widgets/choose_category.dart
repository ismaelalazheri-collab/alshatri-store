import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChooseCategory extends StatelessWidget {
  const ChooseCategory({super.key, required this.categoryType});
  final TextEditingController categoryType;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is OnChangeFilter,

      builder: (context, state) {
        if (state is GetCategorySuccessState) {
          return _buildBody(state.categories,context);
        } else if (state is GetCategoryLoadingState) {
          return const CircularProgressIndicator.adaptive();
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        }

        return SizedBox.fromSize();
      },
    );
  }

  Widget _buildBody(List<CategoryModel> categories, BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        border: AppBorder.border(context),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButton<String>(
        value: categoryType.text,
        hint: Text('اختر العملة', style: context.textTheme.bodyMedium),
        borderRadius: BorderRadius.circular(8.r),
        underline: const SizedBox.shrink(),
        menuWidth: 130.w,
        padding: EdgeInsets.symmetric(horizontal: 15.w),
        dropdownColor: context.customColors?.backgroundTextField,
        icon: const Icon(AppIcons.chevronDown, size: defaultIconSize / 1.5),
        onChanged: (String? newValue) {
          categoryType.text = newValue!;
        },
        items: categories.map<DropdownMenuItem<String>>((CategoryModel value) {
          return DropdownMenuItem<String>(
            value: value.id,
            child: Text(value.name, style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.sp)),
          );
        }).toList(),
      ),
    );
  }
}

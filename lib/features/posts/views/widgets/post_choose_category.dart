import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostChooseCategory extends StatelessWidget {
  const PostChooseCategory({super.key, required this.categories});
  final List<CategoryModel> categories;
  @override
  Widget build(BuildContext context) {
    final PostsCubit postsCubit = context.read<PostsCubit>();

    return Scaffold(
      appBar: BaseAppBar(
        title: Text('القِسم المستهدف', style: context.textTheme.titleLarge),
        size: const Size.fromHeight(kToolbarHeight),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
        child: _buildBodyContent(postsCubit, categories),
      ),
    );
  }

  ValueListenableBuilder<CategoryModel> _buildBodyContent(
    PostsCubit postsCubit,
    List<CategoryModel> categories,
  ) {
    return ValueListenableBuilder(
      valueListenable: postsCubit.categoryTypeNotifier,
      builder: (context, categoryType, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "يرجى تحديد القِسم المناسب لنشر المحتوى لضمان وصوله إلى الجمهور المستهدف بشكل فعّال.",
                style: context.textTheme.bodyMedium,
              ),
              SizedBox(height: defaultPadding.h),
              Text("اختر قِسم", style: context.textTheme.titleMedium),

              ...List.generate(categories.length, (index) {
                return SizedBox(
                  width: double.infinity, // This provides horizontal constraints
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: RadioListTile<CategoryModel>(
                      dense: true,
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return context.themeData.primaryColor;
                        }
                        return Colors.grey.shade500;
                      }),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        categories[index].name,
                        style: context.textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      secondary: Container(
                        width: 40.w,
                        height: 40.h,
                        clipBehavior: Clip.hardEdge,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: CacheImageWidget(url: categories[index].image, fit: BoxFit.cover),
                      ),
                      controlAffinity: ListTileControlAffinity.trailing,
                      activeColor: AppColors.kPrimaryColor,
                      value: categories[index],
                      groupValue: categoryType,
                      onChanged: (value) {
                        postsCubit.categoryTypeNotifier.value = value!;
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

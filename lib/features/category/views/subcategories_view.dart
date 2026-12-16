import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/category/views/category_options_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubcategoriesView extends StatefulWidget {
  const SubcategoriesView({super.key, required this.parentCategory});

  final CategoryModel parentCategory;

  @override
  State<SubcategoriesView> createState() => _SubcategoriesViewState();
}

class _SubcategoriesViewState extends State<SubcategoriesView> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<CategoryCubit>(
      create: (context) => getIt<CategoryCubit>()..getSubcategories(widget.parentCategory.id),
      child: Scaffold(
        appBar: BaseAppBar(
        useCustomBackIconButton: true,
        title: Text(
          widget.parentCategory.name,
          style: context.textTheme.titleLarge?.copyWith(
            color: context.isDark ? null : context.customColors?.primaryColor,
          ),
        ),
        size: const Size.fromHeight(kToolbarHeight),
      ),
      body: BlocListener<CategoryCubit, CategoryState>(
        listenWhen: (previous, current) =>
            current is UpdateCategorySuccessState || current is DeleteCategorySuccessState,
        listener: (context, state) {
          if (state is UpdateCategorySuccessState || state is DeleteCategorySuccessState) {
            // Refresh subcategories list when subcategory is updated or deleted
            context.read<CategoryCubit>().getSubcategories(widget.parentCategory.id);
          }
        },
        child: BlocBuilder<CategoryCubit, CategoryState>(
          buildWhen: (previous, current) =>
              current is GetSubcategoriesLoadingState ||
              current is GetSubcategoriesSuccessState ||
              current is GetSubcategoriesErrorState,
          builder: (context, state) {
            if (state is GetSubcategoriesLoadingState) {
              return SizedBox(
                height: 20.h,
                child: const Center(child: CircularProgressIndicator.adaptive()),
              );
            } else if (state is GetSubcategoriesSuccessState) {
              return _buildSubcategoriesContent(state.subcategories);
            } else if (state is GetSubcategoriesErrorState) {
              return NotFoundData(error: state.error);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    ),
    );
  }

  Widget _buildSubcategoriesContent(List<CategoryModel> subcategories) {
    return Column(
      children: [
        Expanded(
          child: subcategories.isEmpty
              ? Center(
                  child: Text(
                    'لا توجد أقسام فرعية',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                )
              : GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.w,
                  ),
                  itemCount: subcategories.length,
                  padding: EdgeInsets.all(defaultPadding.w)
                      .copyWith(bottom: context.padding.bottom + defaultPadding.h),
                  itemBuilder: (context, index) {
                    final subcategory = subcategories[index];
                    final categoryCubit = context.read<CategoryCubit>();
                    final currentUserId = categoryCubit.auth.currentUser?.uid;
                    final isOwner = currentUserId != null && currentUserId == subcategory.ownerId;
                    
                    return InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutesConstants.allToolsView,
                          arguments: subcategory.name,
                        );
                      },
                      onLongPress: isOwner
                          ? () {
                              CategoryOptionsDialog.show(
                                context: context,
                                category: subcategory,
                                categoryCubit: categoryCubit,
                              );
                            }
                          : null,
                      child: Container(
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          border: AppBorder.border(context),
                          color: context.isDark ? null : context.themeData.cardColor,
                          gradient: context.isDark ? AppLinearGradient.newGradient : null,
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: CacheImageWidget(
                                url: subcategory.image,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              subcategory.name,
                              style: context.textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        // Button to show all tools from parent category
        Padding(
          padding: EdgeInsets.all(defaultPadding.w),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final names = <String>[
                  widget.parentCategory.name,
                  ...subcategories.map((e) => e.name),
                ];
                Navigator.pushNamed(
                  context,
                  AppRoutesConstants.allToolsView,
                  arguments: names,
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'عرض جميع أدوات ${widget.parentCategory.name}',
                style: TextStyle(fontSize: 16.sp),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/views/category_options_dialog.dart';
import 'package:building_materials/features/category/views/company_categories_view.dart';
import 'package:building_materials/features/category/views/subcategories_view.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/views/company_options_dialog.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/router/routes_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/cache_image.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../category/data/category_model.dart';
import '../../company/data/company_model.dart';

typedef ToolQueryBuilderSnapshot = FirestoreQueryBuilderSnapshot<Map<String, dynamic>>;

class BuildingToolsView extends StatefulWidget {
  const BuildingToolsView({super.key});

  @override
  State<BuildingToolsView> createState() => _BuildingToolsViewState();
}

class _BuildingToolsViewState extends State<BuildingToolsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _appliedInitialTab = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<CategoryCubit>().getAllCategories();
    context.read<CompanyCubit>().getAllCompanies();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _maybeSwitchToCompaniesTab() {
    if (_appliedInitialTab) return;
    final homeCubit = context.read<HomeCubit>();
    if (homeCubit.selectedIndex != 1) return;
    if (homeCubit.selectedDepartmentIndex.value != 1) return;
    _appliedInitialTab = true;
    homeCubit.selectedDepartmentIndex.value = 0;
    _tabController.animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeSwitchToCompaniesTab();
    });
    return BlocListener<CompanyCubit, CompanyState>(
      listenWhen: (previous, current) =>
          current is UpdateCompanySuccessState || current is DeleteCompanySuccessState,
      listener: (context, state) {
        if (state is UpdateCompanySuccessState || state is DeleteCompanySuccessState) {
          // Refresh companies list when company is updated or deleted
          context.read<CompanyCubit>().getAllCompanies();
        }
      },
      child: BlocListener<CategoryCubit, CategoryState>(
        listenWhen: (previous, current) =>
            current is UpdateCategorySuccessState || current is DeleteCategorySuccessState,
        listener: (context, state) {
          if (state is UpdateCategorySuccessState || state is DeleteCategorySuccessState) {
            // Refresh categories list when category is updated or deleted
            context.read<CategoryCubit>().getAllCategories();
          }
        },
        child: Scaffold(
          appBar: _appBar(),
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'الأقسام'),
                  Tab(text: 'الشركات'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_buildCategoriesTab(), _buildCompaniesTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesTab() {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is GetCategoryErrorState,
      builder: (context, state) {
        if (state is GetCategorySuccessState) {
          return _buildBodyToolBodyContent(state.categories);
        } else if (state is GetCategoryLoadingState) {
          return SizedBox(
            height: 20.h,
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCompaniesTab() {
    return BlocBuilder<CompanyCubit, CompanyState>(
      buildWhen: (previous, current) =>
          current is GetCompanyLoadingState ||
          current is GetCompanySuccessState ||
          current is GetCompanyErrorState,
      builder: (context, state) {
        if (state is GetCompanySuccessState) {
          return _buildCompaniesGrid(state.companies);
        } else if (state is GetCompanyLoadingState) {
          return SizedBox(
            height: 20.h,
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        } else if (state is GetCompanyErrorState) {
          return NotFoundData(error: state.error);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCompaniesGrid(List<CompanyModel> companies) {
    if (companies.isEmpty) {
      return Center(
        child: Text('لا توجد شركات', style: TextStyle(fontSize: 16.sp)),
      );
    }
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.w,
      ),
      itemCount: companies.length,
      padding: EdgeInsets.all(defaultPadding.w).copyWith(bottom: context.padding.bottom),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CompanyCategoriesView(company: companies[index]),
              ),
            );
          },
          onLongPress: () {
            final companyCubit = context.read<CompanyCubit>();
            final currentUserId = companyCubit.auth.currentUser?.uid;
            // Only show dialog if user is the owner
            if (currentUserId != null && currentUserId == companies[index].ownerId) {
              CompanyOptionsDialog.show(
                context: context,
                company: companies[index],
                companyCubit: companyCubit,
              );
            } else {
              // Show message if user is not the owner
              // CustomToast.showErrorToast('يمكن فقط لمالك الشركة تعديلها أو حذفها');
            }
          },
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
                  child: CacheImageWidget(url: companies[index].image, fit: BoxFit.cover),
                ),
                SizedBox(height: 10.h),
                Text(
                  companies[index].name,
                  style: context.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }

  /* 



 */
  Widget _buildBodyToolBodyContent(List<CategoryModel> categories) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.w,
      ),
      itemCount: categories.length,
      padding: EdgeInsets.all(
        defaultPadding.w,
      ).copyWith(bottom: context.padding.bottom + defaultPadding.h),
      itemBuilder: (context, index) {
        final category = categories[index];
        return FutureBuilder<bool>(
          future: context.read<CategoryCubit>().hasSubcategories(category.id),
          builder: (context, snapshot) {
            final hasSubcategories = snapshot.data ?? false;
            return GestureDetector(
              onTap: () async {
                if (hasSubcategories) {
                  // Navigate to subcategories view
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SubcategoriesView(parentCategory: category),
                    ),
                  );
                } else {
                  // Navigate directly to tools view
                  Navigator.pushNamed(
                    context,
                    AppRoutesConstants.allToolsView,
                    arguments: index == 0 ? null : category.name,
                  );
                }
              },
              onLongPress: () {
                final categoryCubit = context.read<CategoryCubit>();
                final currentUserId = categoryCubit.auth.currentUser?.uid;
                // Only show dialog if user is the owner
                if (currentUserId != null && currentUserId == category.ownerId) {
                  CategoryOptionsDialog.show(
                    context: context,
                    category: category,
                    categoryCubit: categoryCubit,
                  );
                } else {
                  // Show message if user is not the owner
                  CustomToast.showErrorToast('يمكن فقط لمالك القسم تعديله أو حذفه');
                }
              },
              child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  border: AppBorder.border(context),
                  color: context.isDark ? null : context.themeData.cardColor,
                  gradient: context.isDark ? AppLinearGradient.newGradient : null,
                ),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: CacheImageWidget(url: category.image, fit: BoxFit.cover),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          category.name,
                          style: context.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                    // Visual indicator for subcategories
                    if (hasSubcategories)
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.folder, color: Colors.white, size: 16.sp),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  BaseAppBar _appBar() {
    return BaseAppBar(
      useCustomBackIconButton: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/splash.png',
            width: 70.w,
            height: 70.h,
            fit: BoxFit.cover,
            // colorBlendMode: BlendMode.srcIn,
            // color: context.isDark ? null : context.customColors?.primaryColor,
          ),
          Text(
            'جميع الاقسام',
            style: context.textTheme.titleLarge?.copyWith(
              color: context.isDark ? null : context.customColors?.primaryColor,
            ),
          ),
        ],
      ),

      size: const Size.fromHeight(kToolbarHeight),
    );
  }
}

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef ToolQueryBuilderSnapshot = FirestoreQueryBuilderSnapshot<Map<String, dynamic>>;

class OrderManagementView extends StatefulWidget {
  const OrderManagementView({super.key});

  @override
  State<OrderManagementView> createState() => _OrderManagementViewState();
}

class _OrderManagementViewState extends State<OrderManagementView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    context.read<CategoryCubit>().getAllCategoriesWithoutFilter();
    context.read<CompanyCubit>().getAllCompanies();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text('إدارة الترتيب', style: context.textTheme.titleLarge),
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'الأقسام'),
              Tab(text: 'الأدوات'),
              Tab(text: 'الشركات'),
              Tab(text: 'الخدمات'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCategoriesTab(),
                _buildToolsTab(),
                _buildCompaniesTab(),
                _buildServicesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab() {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          current is GetCategoryLoadingState ||
          current is GetCategorySuccessState ||
          current is GetCategoryErrorState ||
          current is UpdateCategoryOrderLoadingState ||
          current is UpdateCategoryOrderSuccessState ||
          current is UpdateCategoryOrderErrorState,
      builder: (context, state) {
        // Get current categories from cubit
        final categories = context.read<CategoryCubit>().categories;

        if (state is GetCategoryLoadingState && categories.isEmpty) {
          return const Center(child: CircularProgressIndicator.adaptive());
        } else if (state is GetCategoryErrorState) {
          return NotFoundData(error: state.error);
        } else if (categories.isEmpty) {
          return const NotFoundData(error: 'لا توجد أقسام');
        }

        // Sort categories by order
        final sortedCategories = List<CategoryModel>.from(categories)
          ..sort((a, b) => a.order.compareTo(b.order));

        return ListView.builder(
          padding: EdgeInsets.all(defaultPadding.w),
          itemCount: sortedCategories.length,
          itemBuilder: (context, index) {
            return _buildCategoryOrderItem(sortedCategories[index]);
          },
        );
      },
    );
  }

  Widget _buildToolsTab() {
    return BlocBuilder<ToolsCubit, ToolsState>(
      buildWhen: (previous, current) =>
          current is UpdateToolOrderLoadingState ||
          current is UpdateToolOrderSuccessState ||
          current is UpdateToolOrderErrorState,
      builder: (context, state) {
        final toolsCubit = context.read<ToolsCubit>();
        final query = toolsCubit.getAllTools(allTools: true);

        return FirestoreQueryBuilder<Map<String, dynamic>>(
          query: query,
          pageSize: 10,
          builder: (context, snapshot, _) {
            // عرض التحميل فقط عند الجلب الأول (لا توجد مستندات بعد)
            if (snapshot.isFetching && snapshot.docs.isEmpty) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (snapshot.hasError) {
              return NotFoundData(error: 'خطأ في تحميل الأدوات: ${snapshot.error}');
            }

            if (snapshot.docs.isEmpty) {
              return const NotFoundData(error: 'لا توجد أدوات');
            }

            try {
              final tools = snapshot.docs
                  .map((doc) {
                    try {
                      return ToolModel.fromMap(doc.data(), doc.id);
                    } catch (e) {
                      debugPrint('Error parsing tool ${doc.id}: $e');
                      return null;
                    }
                  })
                  .where((tool) => tool != null)
                  .cast<ToolModel>()
                  .toList();

              if (tools.isEmpty) {
                return const NotFoundData(error: 'لا توجد أدوات صالحة');
              }

              // Sort tools by order
              tools.sort((a, b) => a.order.compareTo(b.order));

              // عدد العناصر: الأدوات + عنصر إضافي للتحميل عند وجود المزيد
              final itemCount = tools.length +
                  (snapshot.hasMore || snapshot.isFetchingMore ? 1 : 0);

              return ListView.builder(
                padding: EdgeInsets.all(defaultPadding.w),
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  // تحميل المزيد عند الوصول لآخر عنصر
                  if (snapshot.hasMore && index == tools.length - 1) {
                    snapshot.fetchMore();
                  }

                  // عنصر مؤشر التحميل في النهاية
                  if (index >= tools.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(child: CircularProgressIndicator.adaptive()),
                    );
                  }

                  return _buildToolOrderItem(tools[index]);
                },
              );
            } catch (e) {
              debugPrint('Error building tools list: $e');
              return NotFoundData(error: 'خطأ في عرض الأدوات: $e');
            }
          },
        );
      },
    );
  }

  Widget _buildServicesTab() {
    return BlocBuilder<ServicesCubit, ServicesState>(
      buildWhen: (previous, current) =>
          current is UpdateServiceOrderLoadingState ||
          current is UpdateServiceOrderSuccessState ||
          current is UpdateServiceOrderErrorState,
      builder: (context, state) {
        final servicesCubit = context.read<ServicesCubit>();
        final query = servicesCubit.getAllServicesForOrdering();

        return FirestoreQueryBuilder<ServiceModel>(
          query: query,
          pageSize: 10,
          builder: (context, snapshot, _) {
            if (snapshot.isFetching && snapshot.docs.isEmpty) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (snapshot.hasError) {
              return NotFoundData(error: 'خطأ في تحميل الخدمات: ${snapshot.error}');
            }

            if (snapshot.docs.isEmpty) {
              return const NotFoundData(error: 'لا توجد خدمات');
            }

            try {
              final services = snapshot.docs
                  .map((doc) {
                    try {
                      return doc.data();
                    } catch (e) {
                      debugPrint('Error parsing service ${doc.id}: $e');
                      return null;
                    }
                  })
                  .where((service) => service != null)
                  .cast<ServiceModel>()
                  .toList();

              if (services.isEmpty) {
                return const NotFoundData(error: 'لا توجد خدمات صالحة');
              }

              services.sort((a, b) => a.order.compareTo(b.order));

              final itemCount = services.length +
                  (snapshot.hasMore || snapshot.isFetchingMore ? 1 : 0);

              return ListView.builder(
                padding: EdgeInsets.all(defaultPadding.w),
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  if (snapshot.hasMore && index == services.length - 1) {
                    snapshot.fetchMore();
                  }

                  if (index >= services.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(child: CircularProgressIndicator.adaptive()),
                    );
                  }

                  return _buildServiceOrderItem(services[index]);
                },
              );
            } catch (e) {
              debugPrint('Error building services list: $e');
              return NotFoundData(error: 'خطأ في عرض الخدمات: $e');
            }
          },
        );
      },
    );
  }

  Widget _buildCompaniesTab() {
    return BlocBuilder<CompanyCubit, CompanyState>(
      buildWhen: (previous, current) =>
          current is GetCompanyLoadingState ||
          current is GetCompanySuccessState ||
          current is GetCompanyErrorState ||
          current is UpdateCompanyOrderLoadingState ||
          current is UpdateCompanyOrderSuccessState ||
          current is UpdateCompanyOrderErrorState,
      builder: (context, state) {
        final companies = context.read<CompanyCubit>().companies;

        if (state is GetCompanyLoadingState && companies.isEmpty) {
          return const Center(child: CircularProgressIndicator.adaptive());
        } else if (state is GetCompanyErrorState) {
          return NotFoundData(error: state.error);
        } else if (companies.isEmpty) {
          return const NotFoundData(error: 'لا توجد شركات');
        }

        final sortedCompanies = List<CompanyModel>.from(companies)
          ..sort((a, b) => a.order.compareTo(b.order));

        return ListView.builder(
          padding: EdgeInsets.all(defaultPadding.w),
          itemCount: sortedCompanies.length,
          itemBuilder: (context, index) {
            return _buildCompanyOrderItem(sortedCompanies[index]);
          },
        );
      },
    );
  }

  Widget _buildCategoryOrderItem(CategoryModel category) {
    final orderController = TextEditingController(text: category.order.toString());

    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) =>
          (current is UpdateCategoryOrderLoadingState && current.categoryId == category.id) ||
          (current is UpdateCategoryOrderSuccessState && current.categoryId == category.id) ||
          (current is UpdateCategoryOrderErrorState),
      builder: (context, state) {
        final isLoading =
            state is UpdateCategoryOrderLoadingState && state.categoryId == category.id;

        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: context.isDark ? null : context.themeData.cardColor,
            gradient: context.isDark ? AppLinearGradient.newGradient : null,
            border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  // Category Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CacheImageWidget(
                      url: category.image,
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Category Name
                  Expanded(child: Text(category.name, style: context.textTheme.titleMedium)),
                  SizedBox(width: 10.w),
                  // Decrement Button
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = (category.order - 1).clamp(0, double.infinity).toInt();
                            orderController.text = newOrder.toString();
                            context.read<CategoryCubit>().updateCategoryOrder(
                              categoryId: category.id,
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                  // Order TextField
                  SizedBox(
                    width: 60.w,
                    child: TextField(
                      controller: orderController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      style: context.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.kPrimaryColor500),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                      ),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              final newOrder = int.tryParse(value) ?? 0;
                              if (newOrder != category.order) {
                                context.read<CategoryCubit>().updateCategoryOrder(
                                  categoryId: category.id,
                                  order: newOrder,
                                );
                              }
                            },
                    ),
                  ),
                  // Increment Button
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = category.order + 1;
                            orderController.text = newOrder.toString();
                            context.read<CategoryCubit>().updateCategoryOrder(
                              categoryId: category.id,
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                ],
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Center(child: CircularProgressIndicator.adaptive()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolOrderItem(ToolModel tool) {
    final orderController = TextEditingController(text: tool.order.toString());

    return BlocBuilder<ToolsCubit, ToolsState>(
      buildWhen: (previous, current) =>
          (current is UpdateToolOrderLoadingState && current.toolId == tool.id) ||
          (current is UpdateToolOrderSuccessState && current.toolId == tool.id) ||
          (current is UpdateToolOrderErrorState),
      builder: (context, state) {
        final isLoading = state is UpdateToolOrderLoadingState && state.toolId == tool.id;

        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: context.isDark ? null : context.themeData.cardColor,
            gradient: context.isDark ? AppLinearGradient.newGradient : null,
            border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  // Tool Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CacheImageWidget(
                      url: tool.images.isNotEmpty ? tool.images.first : '',
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Tool Name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tool.name, style: context.textTheme.titleMedium),
                        SizedBox(height: 4.h),
                        Text(
                          tool.category.name,
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  // Decrement Button
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = (tool.order - 1).clamp(0, double.infinity).toInt();
                            orderController.text = newOrder.toString();
                            context.read<ToolsCubit>().updateToolOrder(
                              toolId: tool.id ?? '',
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                  // Order TextField
                  SizedBox(
                    width: 60.w,
                    child: TextField(
                      controller: orderController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      style: context.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.kPrimaryColor500),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                      ),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              final newOrder = int.tryParse(value) ?? 0;
                              if (newOrder != tool.order) {
                                context.read<ToolsCubit>().updateToolOrder(
                                  toolId: tool.id ?? '',
                                  order: newOrder,
                                );
                              }
                            },
                    ),
                  ),
                  // Increment Button
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = tool.order + 1;
                            orderController.text = newOrder.toString();
                            context.read<ToolsCubit>().updateToolOrder(
                              toolId: tool.id ?? '',
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                ],
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Center(child: CircularProgressIndicator.adaptive()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompanyOrderItem(CompanyModel company) {
    final orderController = TextEditingController(text: company.order.toString());

    return BlocBuilder<CompanyCubit, CompanyState>(
      buildWhen: (previous, current) =>
          (current is UpdateCompanyOrderLoadingState && current.companyId == company.id) ||
          (current is UpdateCompanyOrderSuccessState && current.companyId == company.id) ||
          current is UpdateCompanyOrderErrorState,
      builder: (context, state) {
        final isLoading = state is UpdateCompanyOrderLoadingState && state.companyId == company.id;

        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: context.isDark ? null : context.themeData.cardColor,
            gradient: context.isDark ? AppLinearGradient.newGradient : null,
            border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CacheImageWidget(
                      url: company.image,
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(child: Text(company.name, style: context.textTheme.titleMedium)),
                  SizedBox(width: 10.w),
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = (company.order - 1).clamp(0, double.infinity).toInt();
                            orderController.text = newOrder.toString();
                            context.read<CompanyCubit>().updateCompanyOrder(
                              companyId: company.id,
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                  SizedBox(
                    width: 60.w,
                    child: TextField(
                      controller: orderController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      style: context.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.kPrimaryColor500),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                      ),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              final newOrder = int.tryParse(value) ?? 0;
                              if (newOrder != company.order) {
                                context.read<CompanyCubit>().updateCompanyOrder(
                                  companyId: company.id,
                                  order: newOrder,
                                );
                              }
                            },
                    ),
                  ),
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = company.order + 1;
                            orderController.text = newOrder.toString();
                            context.read<CompanyCubit>().updateCompanyOrder(
                              companyId: company.id,
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                ],
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Center(child: CircularProgressIndicator.adaptive()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceOrderItem(ServiceModel service) {
    final orderController = TextEditingController(text: service.order.toString());

    return BlocBuilder<ServicesCubit, ServicesState>(
      buildWhen: (previous, current) =>
          (current is UpdateServiceOrderLoadingState && current.serviceId == service.id) ||
          (current is UpdateServiceOrderSuccessState && current.serviceId == service.id) ||
          (current is UpdateServiceOrderErrorState),
      builder: (context, state) {
        final isLoading =
            state is UpdateServiceOrderLoadingState && state.serviceId == service.id;

        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: context.isDark ? null : context.themeData.cardColor,
            gradient: context.isDark ? AppLinearGradient.newGradient : null,
            border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CacheImageWidget(
                      url: service.images.isNotEmpty ? service.images.first : '',
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: context.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          service.workType.titleAr,
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder =
                                (service.order - 1).clamp(0, double.infinity).toInt();
                            orderController.text = newOrder.toString();
                            context.read<ServicesCubit>().updateServiceOrder(
                              serviceId: service.id ?? '',
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                  SizedBox(
                    width: 60.w,
                    child: TextField(
                      controller: orderController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      style: context.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.kPrimaryColor500),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
                        ),
                      ),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              final newOrder = int.tryParse(value) ?? 0;
                              if (newOrder != service.order) {
                                context.read<ServicesCubit>().updateServiceOrder(
                                  serviceId: service.id ?? '',
                                  order: newOrder,
                                );
                              }
                            },
                    ),
                  ),
                  IconButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final newOrder = service.order + 1;
                            orderController.text = newOrder.toString();
                            context.read<ServicesCubit>().updateServiceOrder(
                              serviceId: service.id ?? '',
                              order: newOrder,
                            );
                          },
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.kPrimaryColor500,
                  ),
                ],
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Center(child: CircularProgressIndicator.adaptive()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

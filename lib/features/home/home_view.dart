import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:building_materials/features/home/widgets/categories_section.dart';
import 'package:building_materials/features/home/widgets/contact_sales.dart';
import 'package:building_materials/features/home/widgets/subcategories_section.dart';
import 'package:building_materials/features/home/widgets/tools_section/tools_added_recently.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/services/services_locator.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/base_app_bar.dart';
import '../category/cubit/category_cubit.dart';
import '../company/data/company_repository.dart';
import '../posts/cubit/posts_cubit.dart';
import '../tools/views/tool_add_or_update_view.dart';
import '../tools/views/widgets/tool_app_bar.dart';
import 'cubit/home_companies_cubit.dart';
import 'widgets/best_seller_tools/best_seller_tools.dart';
import 'widgets/company_info_section.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/home_companies_section.dart';
import 'widgets/home_image_slider.dart';
import 'widgets/home_tab_bar_section.dart';
import 'widgets/posts_section/posts_most_likes.dart';
import 'widgets/show_more_widget.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late SearchController _searchController;
  late TabController controller;
  late ValueNotifier<BuildingToolsShape> favoriteShape;

  @override
  void initState() {
    super.initState();
    _searchController = SearchController();
    favoriteShape = ValueNotifier(BuildingToolsShape.gird);
    controller = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    controller.dispose();
    favoriteShape.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: _appBar(),
      body: _bodyContent(context),

      // whatsapp
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Stack _bodyContent(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -40.h,
          right: 0,
          left: 0,
          bottom: 0,
          child: RefreshIndicator(
            color: AppColors.kPrimaryColor,
            onRefresh: () async => setState(() {
              context.read<CategoryCubit>().getAllCategories();
            }),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                top: 20.h,
                right: defaultPadding.w,
                left: defaultPadding.w,
                bottom: context.padding.bottom,
              ),
              child: Column(
                children: [
                  const ContactSales(),

                  SizedBox(height: defaultPadding.h),
                  const HomeTabBarSection(),
                  SizedBox(height: defaultPadding.h),

                  const HomeImageSlider(),
                  SizedBox(height: defaultPadding.h),

                  const CompanyInfoSection(),
                  SizedBox(height: defaultPadding.h),

                  const HomeImageSlider(showTitles: true),
                  SizedBox(height: defaultPadding.h),
                  _categoriesSection(),
                  SizedBox(height: defaultPadding.h),
                  _homeCompaniesSection(),
                  SizedBox(height: defaultPadding.h),
                  _bestSellerToolsSection(),
                  SizedBox(height: defaultPadding.h),

                  _toolSection(),
                  SizedBox(height: defaultPadding.h),
                  _postsSection(),
                  SizedBox(height: defaultPadding.h),
                  const SubcategoriesSection(),
                  SizedBox(height: defaultPadding.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Column _categoriesSection() {
    return Column(
      children: [
        ShowMoreWidget(
          isAdmin: false,
          title: 'الأقسام',
          onTap: () => context.read<HomeCubit>().goToToolView(),
          subtitle: 'عرض المزيد',
        ),
        SizedBox(height: 15.h),
        const CategoriesSection(),
      ],
    );
  }

  Column _homeCompaniesSection() {
    return Column(
      children: [
        ShowMoreWidget(
          isAdmin: false,
          title: 'الشركات',
          subtitle: 'عرض المزيد',
          onTap: () {
            context.read<HomeCubit>()
              ..selectedDepartmentIndex.value = 1
              ..goToToolView();
          },
        ),
        SizedBox(height: 15.h),
        BlocProvider(
          create: (context) =>
              HomeCompaniesCubit(companyRepository: getIt<BaseCompanyRepository>()),
          child: const HomeCompaniesSection(),
        ),
      ],
    );
  }

  Column _bestSellerToolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المنتجات الأكثر مبيعاً', style: context.textTheme.titleLarge),
        SizedBox(height: 15.h),

        FractionallySizedBox(
          widthFactor: 1.1,
          child: BlocProvider(
            create: (context) => getIt<PostsCubit>(),
            child: const BestSellerTools(),
          ),
        ),
      ],
    );
  }

  Column _toolSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (context.read<HomeCubit>().isAdmin)
          ShowMoreWidget(
            subtitle: context.read<HomeCubit>().isAdmin ? 'إضافة أداة' : 'عرض المزيد',
            isAdmin: context.read<HomeCubit>().isAdmin,
            title: context.read<HomeCubit>().isAdmin
                ? 'الأدوات الخاصة بي'
                : 'أدوات تم إضافتها مؤخراً',
            onTap: () {
              if (context.read<HomeCubit>().isAdmin) {
                Navigator.pushNamed(
                  context,
                  AppRoutesConstants.addOrUpdateToolView,
                  arguments: AddOrUpdateToolViewParameters(tool: null, imageUrl: null),
                );
              } else {
                context.read<HomeCubit>()
                  ..selectedDepartmentIndex.value = 0
                  ..goToToolView();
              }
            },
          )
        else
          Text('أدوات تم إضافتها مؤخراً', style: context.textTheme.titleLarge),

        SizedBox(height: 15.h),
        const FractionallySizedBox(widthFactor: 1.05, child: ToolsAddedRecently()),
      ],
    );
  }

  Column _postsSection() {
    return Column(
      children: [
        ShowMoreWidget(
          isAdmin: context.read<HomeCubit>().isAdmin,
          title: context.read<HomeCubit>().isAdmin ? 'العروض الخاصة بي' : 'العروض الأكثر إعجابًا',
          onTap: () {
            if (context.read<HomeCubit>().isAdmin) {
              Navigator.pushNamed(context, AppRoutesConstants.addOrUpdatePostView);
            } else {
              Navigator.pushNamed(context, AppRoutesConstants.postsView);
            }
          },
          subtitle: context.read<HomeCubit>().isAdmin ? 'إضافة عروض' : 'عرض المزيد',
        ),
        SizedBox(height: 15.h),
        FractionallySizedBox(
          widthFactor: 1.1,
          child: BlocProvider(
            create: (context) => getIt<PostsCubit>(),
            child: const PostsMostLikes(),
          ),
        ),
      ],
    );
  }

  BaseAppBar _appBar() {
    return BaseAppBar(
      customAppBar: HomeAppBar(searchController: _searchController),
      size: Size.fromHeight((kToolbarHeight * 3).h),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

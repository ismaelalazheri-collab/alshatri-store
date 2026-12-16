import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/category/views/company_categories_view.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:building_materials/features/home/cubit/home_companies_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeCompaniesSection extends StatefulWidget {
  const HomeCompaniesSection({super.key});

  @override
  State<HomeCompaniesSection> createState() => _HomeCompaniesSectionState();
}

class _HomeCompaniesSectionState extends State<HomeCompaniesSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeCompaniesCubit>().fetchCompanies();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCompaniesCubit, HomeCompaniesState>(
      buildWhen: (previous, current) =>
          current is HomeCompaniesLoading ||
          current is HomeCompaniesSuccess ||
          current is HomeCompaniesError,
      builder: (context, state) {
        if (state is HomeCompaniesLoading) {
          return SizedBox(
            height: 200.h,
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        if (state is HomeCompaniesError) {
          return NotFoundData(error: state.message);
        }
        if (state is HomeCompaniesSuccess) {
          if (state.companies.isEmpty) {
            return SizedBox(
              height: 80.h,
              child: Center(
                child: Text('لا توجد شركات', style: TextStyle(fontSize: 16.sp)),
              ),
            );
          }
          return _buildCompaniesHorizontal(context, state.companies);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCompaniesHorizontal(BuildContext context, List<CompanyModel> companies) {
    return SizedBox(
      height: 180.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: companies.length,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          return SizedBox(
            width: 140.w,
            child: _CompanyCard(company: companies[index]),
          );
        },
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company});

  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CompanyCategoriesView(company: company)),
        );
      },
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: AppBorder.border(context),
          color: context.isDark ? null : context.themeData.cardColor,
          gradient: context.isDark ? AppLinearGradient.newGradient : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: CacheImageWidget(url: company.image, fit: BoxFit.cover),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              child: Text(
                company.name,
                style: context.textTheme.titleMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

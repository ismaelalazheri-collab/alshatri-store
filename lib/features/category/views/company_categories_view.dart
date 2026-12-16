import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/firestore_data_fetcher.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/widgets/all_tools_app_bar.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/services_locator.dart';
import '../../home/widgets/tools_section/tool_recently_added_card.dart';

typedef ToolQueryBuilderSnapshot = FirestoreQueryBuilderSnapshot<Map<String, dynamic>>;

class CompanyCategoriesView extends StatelessWidget {
  const CompanyCategoriesView({super.key, required this.company});

  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ToolsCubit>(
      create: (context) => getIt<ToolsCubit>(),
      child: Scaffold(
        appBar: BaseAppBar(
          size: Size.fromHeight((kToolbarHeight * 2.0).h),
          customAppBar: AllToolsAppBar(searchController: SearchController()),
        ),
        body: BlocBuilder<ToolsCubit, ToolsState>(
          buildWhen: (previous, current) => current is OnChangeFilter,
          builder: (context, state) {
            return FirestoreDataFetcher<Map<String, dynamic>>(
              query: context.read<ToolsCubit>().getAllTools(
                allTools: true,
                companyName: company.name,
              ),
              pageSize: 10,
              emptyWidget: _onEmpty(context),
              errorWidget: (context, error) {
                return NotFoundData(error: error);
              },
              loadingWidget: _onLoading(context),
              successWidget: (context, snapshot) => _onSuccess(snapshot, context),
            );
          },
        ),
      ),
    );
  }

  Widget _onSuccess(ToolQueryBuilderSnapshot snapshot, BuildContext context) {
    final listBuildingTools = snapshot.docs.map((document) {
      return ToolModel.fromMap(document.data(), document.id);
    }).toList();

    // Sort tools by order
    listBuildingTools.sort((a, b) => a.order.compareTo(b.order));

    context.read<ToolsCubit>().tools
      ..clear()
      ..addAll(listBuildingTools);

    if (listBuildingTools.isEmpty) {
      return _onEmpty(context);
    }

    return GridView.builder(
      controller: PrimaryScrollController.maybeOf(context),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.w,
      ),
      itemCount: snapshot.docs.length + (snapshot.hasMore ? 1 : 0),
      padding: EdgeInsets.all(defaultPadding.w),
      itemBuilder: (context, index) {
        if (index == snapshot.docs.length) {
          snapshot.fetchMore();
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator.adaptive(),
            ),
          );
        }
        return ToolRecentlyAddedCard(
          enableHeroAnimation: false,
          buildingTool: listBuildingTools,
          index: index,
          isBestSellerTools: false,
        );
      },
    );
  }

  Widget _onLoading(BuildContext context) {
    return const CircularProgressIndicator.adaptive();
  }

  Widget _onEmpty(BuildContext context) {
    return const NotFoundData(error: 'لا توجد أدوات لهذه الشركة');
  }
}

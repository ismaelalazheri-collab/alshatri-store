import 'package:building_materials/features/tools/views/tools_view.dart';
import 'package:building_materials/features/tools/views/widgets/all_tools_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/string_extension.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/firestore_data_fetcher.dart';
import '../../../core/widgets/not_found_data.dart';
import '../../home/widgets/tools_section/tool_recently_added_card.dart';
import '../cubit/tools_cubit.dart';
import '../data/tool_model.dart';

class AllToolsView extends StatefulWidget {
  const AllToolsView({super.key, this.categoryName, this.categoryNames});

  final String? categoryName;
  final List<String>? categoryNames;

  @override
  State<AllToolsView> createState() => _AllToolsViewState();
}

class _AllToolsViewState extends State<AllToolsView> {
  late final SearchController _searchController;
  Future<Response<String, List<ToolModel>>>? _mergedFuture;

  List<String>? get _resolvedCategoryNames {
    if (widget.categoryNames != null && widget.categoryNames!.isNotEmpty) {
      return widget.categoryNames;
    }
    if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
      return [widget.categoryName!];
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _searchController = SearchController();
    final names = _resolvedCategoryNames;
    if (names != null && names.length > 10) {
      _mergedFuture = getIt<ToolsCubit>().fetchToolsByCategoryNames(names);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: Size.fromHeight((kToolbarHeight * 2.0).h),
        customAppBar: AllToolsAppBar(searchController: _searchController),
      ),
      body: _mergedFuture != null ? _buildMergedBody(context) : _buildFirestoreBody(context),
    );
  }

  Widget _buildMergedBody(BuildContext context) {
    return FutureBuilder<Response<String, List<ToolModel>>>(
      future: _mergedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        final data = snapshot.data;
        if (data is Failure<String, List<ToolModel>>) {
          return NotFoundData(error: data.failure.validate());
        }
        if (data is Success<String, List<ToolModel>>) {
          final listBuildingTools = List<ToolModel>.from(data.success);
          listBuildingTools.sort((a, b) => a.order.compareTo(b.order));
          if (listBuildingTools.isEmpty) {
            return _onEmpty(context);
          }
          context.read<ToolsCubit>().tools
            ..clear()
            ..addAll(listBuildingTools);
          return GridView.builder(
            controller: PrimaryScrollController.maybeOf(context),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.w,
            ),
            itemCount: listBuildingTools.length,
            padding: EdgeInsets.all(defaultPadding.w),
            itemBuilder: (context, index) {
              return ToolRecentlyAddedCard(
                enableHeroAnimation: false,
                buildingTool: listBuildingTools,
                index: index,
                isBestSellerTools: false,
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildFirestoreBody(BuildContext context) {
    return BlocBuilder<ToolsCubit, ToolsState>(
      buildWhen: (previous, current) => current is OnChangeFilter,
      builder: (context, state) {
        return FirestoreDataFetcher<Map<String, dynamic>>(
          query: context.read<ToolsCubit>().getAllTools(
            allTools: true,
            categoryNames: _resolvedCategoryNames,
          ),
          pageSize: 10,
          emptyWidget: _onEmpty(context),
          errorWidget: (context, error) => NotFoundData(error: error),
          loadingWidget: const CircularProgressIndicator.adaptive(),
          successWidget: (context, snapshot) => _onSuccess(snapshot, context),
        );
      },
    );
  }

  Widget _onSuccess(ToolQueryBuilderSnapshot snapshot, BuildContext context) {
    final listBuildingTools = snapshot.docs.map((document) {
      return ToolModel.fromMap(document.data(), document.id);
    }).toList();

    listBuildingTools.sort((a, b) => a.order.compareTo(b.order));

    context.read<ToolsCubit>().tools
      ..clear()
      ..addAll(listBuildingTools);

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

  Widget _onEmpty(BuildContext context) {
    return const NotFoundData(error: 'لاتوجد أدوات لهذا القسم !');
  }
}

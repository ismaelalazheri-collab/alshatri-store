import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/core/widgets/firestore_data_fetcher.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/tools_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ManageBestSellersView extends StatelessWidget {
  const ManageBestSellersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: Size.fromHeight(kToolbarHeight.h),
        customAppBar: AppBar(
          title: Text('إدارة الأكثر مبيعاً', style: context.textTheme.titleLarge),
          centerTitle: true,
        ),
      ),
      body: BlocListener<ToolsCubit, ToolsState>(
        listener: (context, state) {
          if (state is UpdateBestSellerSuccessState) {
            CustomToast.showSuccessToast('تم تحديث المنتج كأكثر مبيعاً بنجاح');
          } else if (state is UpdateBestSellerErrorState) {
            CustomToast.showErrorToast(state.error);
          }
        },
        child: BlocBuilder<ToolsCubit, ToolsState>(
          buildWhen: (previous, current) => current is OnChangeFilter,
          builder: (context, state) {
            return FirestoreDataFetcher<Map<String, dynamic>>(
              query: context.read<ToolsCubit>().getAllTools(allTools: true, categoryName: null),
              pageSize: 20,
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

    if (listBuildingTools.isEmpty) {
      return _onEmpty(context);
    }

    return ListView.builder(
      padding: EdgeInsets.all(defaultPadding.w),
      itemCount: snapshot.docs.length + (snapshot.hasMore ? 1 : 0),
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
        final tool = listBuildingTools[index];
        return _buildToolItem(context, tool);
      },
    );
  }

  Widget _buildToolItem(BuildContext context, ToolModel tool) {
    final isBestSeller = tool.bestSeller == 1;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
      ),
      child: Row(
        children: [
          // Tool Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: CacheImageWidget(
              url: tool.images.isNotEmpty ? tool.images.first : '',
              width: 80.w,
              height: 80.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 12.w),
          // Tool Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tool.name,
                  style: context.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  '${tool.price} ${tool.currencyType.title}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.themeData.primaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  tool.location,
                  style: context.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isBestSeller) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppColors.kPrimaryColor500.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      'أكثر مبيعاً',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.kPrimaryColor500,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          // Add as Best Seller Button
          BlocBuilder<ToolsCubit, ToolsState>(
            buildWhen: (previous, current) =>
                current is UpdateBestSellerLoadingState ||
                current is UpdateBestSellerSuccessState ||
                current is UpdateBestSellerErrorState,
            builder: (context, state) {
              final isLoading = state is UpdateBestSellerLoadingState && state.toolId == tool.id;

              return ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                        context.read<ToolsCubit>().updateToolBestSeller(
                          toolId: tool.id!,
                          bestSeller: isBestSeller ? 0 : 1,
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isBestSeller
                      ? AppColors.grey.withValues(alpha: 0.3)
                      : AppColors.kPrimaryColor500,
                  foregroundColor: isBestSeller ? AppColors.grey : Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: isLoading
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isBestSeller ? AppColors.grey : Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        isBestSeller ? 'إزالة' : 'إضافة كأكثر مبيعاً',
                        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _onEmpty(BuildContext context) {
    return const NotFoundData(error: 'لا توجد أدوات متاحة !');
  }

  Widget _onLoading(BuildContext context) {
    return const Center(child: CircularProgressIndicator.adaptive());
  }
}

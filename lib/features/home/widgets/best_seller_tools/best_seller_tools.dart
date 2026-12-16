import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_loading.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_recently_added_card.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/views/widgets/add_tool_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/image/select_image_cubit/select_image_cubit.dart';
import '../../../../core/widgets/not_found_data.dart';
import '../../../tools/data/tool_model.dart';
import '../../cubit/home_cubit.dart';

class BestSellerTools extends StatelessWidget {
  const BestSellerTools({super.key});

  @override
  Widget build(BuildContext context) {
    final toolCubit = context.read<ToolsCubit>();
    return StreamBuilder<List<ToolModel>>(
      stream: context.read<ToolsCubit>().getToolsWithLimit(bestSeller: true),
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ToolsLoading();
        } else if (snapshot.hasError) {
          return Center(child: NotFoundData(error: snapshot.error.toString()));
        } else if (snapshot.data.isEmptyOrNull) {
          context.read<ToolsCubit>().bestSellerTools.clear();
          return _buildCarouselTools(context, [], toolCubit);
        } else {
          context.read<ToolsCubit>().bestSellerTools = snapshot.data!;

          return _buildCarouselTools(context, snapshot.data!, toolCubit);
        }
      },
    );
  }

  Widget _buildCarouselTools(
    BuildContext context,
    List<ToolModel>? buildingTool,
    ToolsCubit toolCubit,
  ) {
    if (buildingTool!.isEmpty) {
      return const NotFoundData(error: 'لاتوجد منتجات أكثر مبيعاً');
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          if (_isShouldShowAddTool(buildingTool, context)) ...[
            BlocProvider<SelectImageCubit>(
              create: (context) => SelectImageCubit(),
              child: const AddToolCard(),
            ),
            SizedBox(width: 5.w),
          ],
          ...List.generate(buildingTool.length, (index) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: BlocProvider.value(
                value: toolCubit,
                child: ToolRecentlyAddedCard(
                  enableHeroAnimation: true,
                  index: index,
                  buildingTool: buildingTool,
                  isBestSellerTools: true,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  bool _isShouldShowAddTool(List<ToolModel>? buildingTool, BuildContext context) =>
      buildingTool.isEmptyOrNull && context.read<HomeCubit>().isAdmin;
}

class ToolsLoading extends StatelessWidget {
  const ToolsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 10.w, children: const [ToolLoading(), ToolLoading(), ToolLoading()]),
    );
  }
}

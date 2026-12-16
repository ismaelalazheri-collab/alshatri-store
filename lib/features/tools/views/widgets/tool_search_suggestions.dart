import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/router/routes_manager.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/price_rich_text.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_location.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:building_materials/features/tools/views/tool_details_view.dart';
import 'package:building_materials/features/tools/views/widgets/tool_search_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ToolSearchSuggestions {
  static List<Widget> buildSuggestions({
    required BuildContext context,
    required BuildContext customContext,
    required SearchController controller,
    required TextTheme textTheme,
    required ToolsCubit toolsCubit,
  }) {
    final keyword = controller.value.text;
    final toolList = toolsCubit.tools;

    final searchFuture = toolsCubit.searchToolsByName(keyword);

    if (keyword.isEmptyOrNull && toolList.isEmptyOrNull) {
      return [
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Center(child: Text('لم تقم بإضافة إدوات بعد')),
        ),
      ];
    }
    return [
      FutureBuilder(
        future: searchFuture,
        builder: (__, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            final list = snapshot.data;
            if (list != null) {
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (BuildContext customContext, int index) {
                  if (list.isEmptyOrNull) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Center(child: Text('لا توجد  نتائج')),
                    );
                  }

                  return _buildListTile(
                    context: context,
                    tool: list[index],
                    onTap: () => _onTaped(
                      controller: controller,
                      list: list,
                      index: index,
                      context: context,
                      customContext: customContext,
                      toolsCubit: toolsCubit,
                    ),
                  );
                },
              );
            }
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (BuildContext customContext, int index) {
              return const ToolSearchLoading();
            },
          );
        },
      ),
    ];
  }

  static Widget _buildListTile({
    required BuildContext context,
    required ToolModel tool,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      title: Text(tool.name, style: context.textTheme.bodyMedium),
      leading: CacheImageWidget(
        url: tool.images.first,
        fit: BoxFit.cover,
        isCircleShimmer: true,
        shapeCircle: true,
        height: 50.w,
        width: 50.w,
      ),
      trailing: PriceRichText(
        defaultColor: true,
        price: tool.price.toString(),
        currency: tool.currencyType.hint,
      ),
      subtitle: ToolLocation(location: tool.location),
    );
  }

  static void _onTaped({
    required SearchController controller,
    required List<ToolModel> list,
    required int index,
    required BuildContext context,
    required BuildContext customContext,
    required ToolsCubit toolsCubit,
  }) {
    controller.closeView(null);
    FocusScope.of(customContext).unfocus();

    const SizedBox.shrink().pushFadeInRoute(
      context,
      pageBuilder: (_, animation, __) {
        return BlocProvider.value(
          value: toolsCubit,
          child: ToolDetailsView(
            initialIndex: index,
            pageTransitionAnimation: animation,
            tools: list,
          ),
        );
      },
    );
  }
}

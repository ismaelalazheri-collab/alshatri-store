import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/back_icon_button.dart';
import '../../../../core/widgets/base_divider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../cubit/tools_cubit.dart';

class ToolFilterBottomSheet {
  void filterBottomSheet({required BuildContext filterContext, required ToolsCubit toolsCubit}) {
    WoltModalSheet.show<void>(
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      context: filterContext,
      pageListBuilder: (modalSheetContext) {
        SortToolTypes currentValue = toolsCubit.sortToolsBy;

        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            stickyActionBar: Padding(
              padding: EdgeInsets.all(defaultPadding.w),
              child: CustomButton(
                label: 'مُتابعة',
                onPressed: () {
                  filterContext.read<ToolsCubit>().changeFilter(currentValue);
                  Navigator.of(modalSheetContext).pop();
                },
              ),
            ),
            topBarTitle: Text(
              'ترتيب',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: Navigator.of(modalSheetContext).pop,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  defaultPadding.w, defaultPadding.h, defaultPadding.w, 100.0.h),
              child: BlocProvider.value(
                value: toolsCubit,
                child: FilterToolsBottomSheet(
                  toolsCubit: toolsCubit,
                  onChanged: (value) {
                    currentValue = value;
                  },
                ),
              ),
            ),
          )
        ];
      },
    );
  }
}

class FilterToolsBottomSheet extends StatelessWidget {
  const FilterToolsBottomSheet({super.key, required this.toolsCubit, required this.onChanged});
  final ToolsCubit toolsCubit;
  final Function(SortToolTypes initialSortIndex) onChanged;
  @override
  Widget build(BuildContext context) {
    SortToolTypes initialSortIndex = toolsCubit.sortToolsBy;
    return StatefulBuilder(
      builder: (context, setState) {
        return ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: const BaseDivider(thickness: 0.25),
          ),
          itemCount: SortToolTypes.values.length,
          itemBuilder: (context, index) {
            return RadioListTile<SortToolTypes>(
              contentPadding: EdgeInsets.zero,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -2),
              title: Text(
                SortToolTypes.values[index].title,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: SortToolTypes.values[index] == initialSortIndex
                      ? context.textTheme.titleLarge!.color
                      : null,
                ),
              ),
              activeColor: AppColors.kPrimaryColor,
              value: SortToolTypes.values[index],
              groupValue: initialSortIndex,
              onChanged: (value) {
                setState(() => initialSortIndex = value!);
                onChanged(value!);
              },
            );
          },
        );
      },
    );
  }
}

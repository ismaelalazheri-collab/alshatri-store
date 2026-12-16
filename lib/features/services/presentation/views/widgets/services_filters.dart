import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';

class ServicesFilters extends StatelessWidget {
  const ServicesFilters({super.key});

  static Color _chipBorderColor(BuildContext context, {required bool isSelected}) {
    if (isSelected) return AppColors.kPrimaryColor;
    return AppColors.grey.withValues(alpha: context.isDark ? 0.45 : 0.35);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServicesCubit>();

    final items = <_FilterItem>[
      const _FilterItem(null, 'الكل'),
      ...WorkType.values.map((t) => _FilterItem(t, t.titleAr)),
    ];

    return BlocBuilder<ServicesCubit, ServicesState>(
      buildWhen: (p, c) => c is OnServicesFilterChanged,
      builder: (context, state) {
        // final scheme = context.themeData.colorScheme;
        final primary = AppColors.kPrimaryColor;
        final chipBackground = context.themeData.cardColor;
        final labelUnselected = context.textTheme.bodyMedium?.color ?? AppColors.white;
        const labelSelected = AppColors.white;

        return SizedBox(
          height: 48.h,

          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final item = items[index];
              final isSelected = cubit.workTypeFilter == item.type;
              return FilterChip(
                showCheckmark: false,
                selected: isSelected,
                label: Text(
                  item.title,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: isSelected ? labelSelected : labelUnselected,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                backgroundColor: chipBackground,
                selectedColor: primary,
                disabledColor: chipBackground,
                side: BorderSide(
                  color: _chipBorderColor(context, isSelected: isSelected),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                onSelected: (selected) {
                  if (selected) {
                    cubit.filterByWorkType(item.type);
                  } else {
                    cubit.filterByWorkType(null);
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _FilterItem {
  final WorkType? type;
  final String title;
  const _FilterItem(this.type, this.title);
}

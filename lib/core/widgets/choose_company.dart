import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChooseCompany extends StatelessWidget {
  const ChooseCompany({super.key, required this.selectedCompanyName, this.onCompanySelected});

  final ValueNotifier<String> selectedCompanyName;
  final Function(String)? onCompanySelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanyCubit, CompanyState>(
      buildWhen: (previous, current) =>
          current is GetCompanyLoadingState ||
          current is GetCompanySuccessState ||
          current is GetCompanyErrorState,
      builder: (context, state) {
        if (state is GetCompanySuccessState) {
          return _buildBodyContent(state.companies);
        } else if (state is GetCompanyLoadingState) {
          return const CircularProgressIndicator.adaptive();
        } else if (state is GetCompanyErrorState) {
          return NotFoundData(error: state.error);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildBodyContent(List<CompanyModel> companies) {
    return ValueListenableBuilder<String>(
      valueListenable: selectedCompanyName,
      builder: (context, selectedName, child) {
        return Container(
          height: 50.h,
          decoration: BoxDecoration(
            color: context.customColors?.formColor,
            border: AppBorder.border(context),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<String>(
            value: selectedName.isEmpty ? null : selectedName,
            hint: Text(
              companies.isEmptyOrNull ? 'لا توجد شركات' : 'اختر الشركة (اختياري)',
              style: context.textTheme.bodyMedium,
            ),
            borderRadius: BorderRadius.circular(8.r),
            underline: const SizedBox.shrink(),
            menuWidth: 130.w,
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            dropdownColor: context.customColors?.backgroundTextField,
            icon: const Icon(AppIcons.chevronDown, size: defaultIconSize / 1.5),
            isExpanded: false,
            onChanged: (String? newValue) {
              selectedCompanyName.value = newValue ?? '';
              onCompanySelected?.call(newValue ?? '');
            },
            items: [
              const DropdownMenuItem<String>(value: '', child: Text('لا شركة')),
              ...companies.map<DropdownMenuItem<String>>((CompanyModel company) {
                return DropdownMenuItem<String>(
                  value: company.name,
                  child: Text(
                    company.name,
                    style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

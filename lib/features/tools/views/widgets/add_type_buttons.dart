import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/tools/cubit/tools_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddTypeButtons extends StatelessWidget {
  const AddTypeButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ToolsCubit, ToolsState>(
      buildWhen: (previous, current) => current is OnChangeAddType,
      builder: (context, state) {
        final cubit = context.read<ToolsCubit>();
        return Row(
          children: [
            _buildButton(AddTypeEnum.tool.index, 'إضافة إداة', cubit, context),
            const SizedBox(width: 16),
            _buildButton(AddTypeEnum.category.index, 'إضافة قسم', cubit, context),
            const SizedBox(width: 16),
            _buildButton(AddTypeEnum.company.index, 'إضافة شركة', cubit, context),
          ],
        );
      },
    );
  }

  Widget _buildButton(int index, String text, ToolsCubit cubit, BuildContext context) {
    bool isSelected = cubit.addType.index == index;

    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          cubit.changeAddType(AddTypeEnum.values[index]);
          context.read<SelectImageCubit>().clearImage();
          context.read<CategoryCubit>().getAllCategories();
          if (AddTypeEnum.values[index] == AddTypeEnum.company) {
            context.read<CompanyCubit>().getAllCompanies();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.kPrimaryColor50 : Colors.white,
          foregroundColor: Colors.black,
          side: BorderSide(
            color: isSelected ? context.themeData.primaryColor : Colors.grey.shade400,
            width: isSelected ? 1.0 : 1.0, // Thicker border when selected
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: context.textTheme.bodyMedium?.copyWith(
            fontFamily: defaultFontFamilyMedium,
            color: isSelected ? context.themeData.primaryColor : null,
          ),
        ),
      ),
    );
  }
}

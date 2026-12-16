import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';
import '../theme/theme.dart';
import 'box_decoration.dart';
import 'custom_button.dart';

class DeleteOrCancelButtons extends StatelessWidget {
  const DeleteOrCancelButtons({
    super.key,
    required this.onDelete,
    this.onCancel,
  });

  final VoidCallback onDelete;
  final VoidCallback? onCancel;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: CustomButton.warning(
            elevation: 0,
            label: 'نعم، حذف',
            onPressed: onDelete,
          ),
        ),
        SizedBox(width: defaultPadding.w),
        Flexible(
          child: CustomButton(
            elevation: 0,
            shadowColor: AppColors.emptyCardColor,
            backgroundColor: AppColors.emptyCardColor,
            labelStyle: context.textTheme.titleLarge,
            gradient: AppLinearGradient.gradientNormalButton(context),
            onPressed: onCancel ?? () => Navigator.pop(context),
            label: 'إلغاء',
          ),
        ),
      ],
    );
  }
}

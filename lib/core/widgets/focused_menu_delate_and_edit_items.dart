import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';

class FocusedMenuDelateAndEditItem {
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  FocusedMenuDelateAndEditItem({required this.onDelete, required this.onEdit});
  List<FocusedMenuItem> focusedMenuItems(BuildContext context) {
    return [
      FocusedMenuItem(
        title: Text(
          'تعديل',
          style: context.textTheme.bodyMedium,
        ),
        trailingIcon: Icon(
          AppIcons.edit,
          color: context.textTheme.bodyMedium?.color,
          size: defaultIconSize.w,
        ),
        onPressed: onEdit,
        backgroundColor: context.customColors?.bottomSheetColor,
      ),
      FocusedMenuItem(
        title: Text(
          'حذف',
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.white,
          ),
        ),
        trailingIcon: Icon(
          AppIcons.delete,
          color: AppColors.white,
          size: defaultIconSize.w,
        ),
        backgroundColor: AppColors.errorDeepColor,
        onPressed: onDelete,
      ),
    ];
  }
}

class FocusedMenuItem {
  Color? backgroundColor;
  Widget title;
  Icon? trailingIcon;
  VoidCallback onPressed;

  FocusedMenuItem(
      {this.backgroundColor, required this.title, this.trailingIcon, required this.onPressed});
}

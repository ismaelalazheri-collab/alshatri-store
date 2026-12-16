import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import 'focused_menu_delate_and_edit_items.dart';

class CustomFocusedMenuHolder extends StatelessWidget {
  const CustomFocusedMenuHolder({
    super.key,
    required this.menuItems,
  });

  final List<FocusedMenuItem> menuItems;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...menuItems.map(
          (data) {
            return Flexible(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  data.onPressed();
                },
                child: Container(
                  alignment: Alignment.center,
                  color: data.backgroundColor ?? Colors.white,
                  height: context.heightDialog.h,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        data.title,
                        if (data.trailingIcon != null) ...[data.trailingIcon!]
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

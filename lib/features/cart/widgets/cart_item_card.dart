import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/color_hex.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/price_rich_text.dart';
import 'package:building_materials/features/cart/cart_view.dart';
import 'package:building_materials/features/home/widgets/tools_section/tool_location.dart';
import 'package:building_materials/features/tools/data/sub_tool_model.dart';
import 'package:building_materials/features/tools/data/tool_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';

class CartItemCard extends StatelessWidget {
  final ToolModel tool;
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final SubToolModel? selectedSubTool;
  final List<String> selectedColors;

  const CartItemCard({
    super.key,
    required this.tool,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
    this.selectedSubTool,
    this.selectedColors = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h, right: defaultPadding.w, left: defaultPadding.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuantityControls(quantity: quantity, onIncrease: onIncrease, onDecrease: onDecrease),
          SizedBox(width: 12.w),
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
                if (selectedSubTool != null) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: context.themeData.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 14.sp,
                          color: context.themeData.primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          selectedSubTool!.name,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.themeData.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 4.h),
                PriceRichText(
                  price: (selectedSubTool?.price ?? tool.price).toStringAsFixed(2),
                  currency: tool.currencyType.hint,
                ),
                if (selectedSubTool?.description.isNotEmpty == true) ...[
                  SizedBox(height: 4.h),
                  Text(
                    selectedSubTool!.description,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (selectedColors.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Text(
                        'الألوان المختارة: ',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: selectedColors.map((colorHex) {
                          return Container(
                            width: 20.w,
                            height: 20.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: HexColor(colorHex),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 8.h),
                ToolLocation(location: tool.location),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          ProductImage(imageUrl: tool.images.first),
        ],
      ),
    );
  }
}

class QuantityControls extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const QuantityControls({
    super.key,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QuantityButton(icon: Icons.add, onPressed: onIncrease),
          Container(
            width: 40.w,
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Center(child: Text(quantity.toString(), style: context.textTheme.titleMedium)),
          ),
          QuantityButton(
            icon: quantity == 1 ? AppIcons.delete : Icons.remove,
            onPressed: onDecrease,
            isDelete: quantity == 1,
          ),
        ],
      ),
    );
  }
}

class QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  final bool isDelete;
  const QuantityButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isDelete = false,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        width: 40.w,
        height: 32.h,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Icon(
          icon,
          size: 18.sp,
          color: isDelete ? AppColors.errorDeepColor : context.textTheme.bodyMedium?.color,
        ),
      ),
    );
  }
}

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/color_hex.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ColorSelector extends StatelessWidget {
  final List<String> colors;
  final List<String> selectedColors;
  final ValueChanged<List<String>> onColorsChanged;

  const ColorSelector({
    super.key,
    required this.colors,
    required this.selectedColors,
    required this.onColorsChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('اختر الألوان:', style: context.textTheme.titleMedium),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: colors.map((colorHex) {
            final isSelected = selectedColors.contains(colorHex);
            return _buildColorCircle(context, colorHex, isSelected);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorCircle(BuildContext context, String colorHex, bool isSelected) {
    return GestureDetector(
      onTap: () {
        final newSelectedColors = List<String>.from(selectedColors);
        if (isSelected) {
          newSelectedColors.remove(colorHex);
        } else {
          newSelectedColors.add(colorHex);
        }
        onColorsChanged(newSelectedColors);
      },
      child: Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HexColor(colorHex),
          border: Border.all(
            color: isSelected
                ? context.themeData.primaryColor
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 4 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.themeData.primaryColor.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 3,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    spreadRadius: 0,
                  ),
                ],
        ),
        child: isSelected
            ? Icon(
                Icons.check,
                color: _getContrastColor(HexColor(colorHex)),
                size: 26.sp,
              )
            : null,
      ),
    );
  }

  Color _getContrastColor(Color color) {
    // Calculate luminance to determine if we should use white or black
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';

class PriceRichText extends StatelessWidget {
  const PriceRichText({
    super.key,
    required this.price,
    required this.currency,
    this.defaultColor = true,
  });
  final String price;
  final String currency;
  final bool defaultColor;
  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: price.toString(),
        style: context.textTheme.titleMedium?.copyWith(
          color: defaultColor ? context.customColors?.primaryColor : AppColors.white,
        ),
        children: [
          WidgetSpan(child: SizedBox(width: 3.w)),
          TextSpan(
            text: currency,
            style: context.textTheme.titleSmall?.copyWith(
              color: defaultColor ? context.customColors?.blackAndWhite : AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

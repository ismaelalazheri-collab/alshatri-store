import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/price_rich_text.dart';
import '../../data/model/product_details_model.dart';

class ProductMessageBar extends StatefulWidget {
  const ProductMessageBar({super.key, required this.productDetails, required this.onPressed});
  final List<ProductDetailsModel> productDetails;
  final VoidCallback onPressed;
  @override
  State<ProductMessageBar> createState() => _ProductMessageBarState();
}

class _ProductMessageBarState extends State<ProductMessageBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.isDark ? const Color(0xff273443) : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 1),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        decoration: BoxDecoration(
          color: context.isDark ? Colors.black45 : AppColors.emptyCardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.productDetails[0].productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontFamily: defaultFontFamilySemiBold,
                      letterSpacing: 0.25,
                    ),
                  ),
                ),
                PriceRichText(
                  price: widget.productDetails[0].productPrice.toString(),
                  currency: widget.productDetails[0].currency,
                ),

                SizedBox(width: 10.w),
                IconButton(
                  visualDensity: const VisualDensity(vertical: -4, horizontal: -4),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: widget.onPressed,
                ),
              ],
            ),

            Row(
              children: [
                Flexible(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SvgPicture.asset(
                        ImagesConstants.location,
                        height: defaultIconSize.w - 10,
                        width: defaultIconSize.w - 10,
                        colorFilter: ColorFilter.mode(
                          context.textTheme.bodySmall!.color!,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Text(
                          widget.productDetails[0].location,
                          style: context.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

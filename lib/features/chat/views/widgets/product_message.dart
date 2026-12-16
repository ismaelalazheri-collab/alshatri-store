import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cache_image.dart';
import '../../data/model/product_details_model.dart';

class ProductMessage extends StatelessWidget {
  const ProductMessage({super.key, required this.productDetails, required this.isSender});
  final List<ProductDetailsModel> productDetails;
  final bool isSender;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSender
            ? const Color(0xFF0D5F4D)
            : context.isDark
            ? HexColor("#D1F4CB")
            : HexColor("#F5F6F6"),
        borderRadius: const BorderRadius.all(Radius.circular(13)),
      ),
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CacheImageWidget(
                url: productDetails.first.productImage,
                fit: BoxFit.cover,
                loadingBorderAll: 10,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  productDetails.first.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: isSender ? AppColors.white : AppColors.black,
                    fontFamily: defaultFontFamilySemiBold,
                    letterSpacing: 0.25,
                  ),
                ),
              ),
              RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  text: productDetails.first.productPrice.toString(),
                  style: context.textTheme.titleSmall?.copyWith(color: AppColors.kPrimaryColor400),
                  children: [
                    WidgetSpan(child: SizedBox(width: 3.w)),
                    TextSpan(
                      text: productDetails.first.currency,

                      style: context.textTheme.titleSmall?.copyWith(
                        color: isSender ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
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
                      colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        productDetails.first.location,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: isSender ? AppColors.white : AppColors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}

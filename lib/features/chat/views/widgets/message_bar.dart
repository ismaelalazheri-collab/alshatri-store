import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:chat_bubbles/message_bars/message_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/model/product_details_model.dart';
import 'product_message_bar.dart';

class CustomMessageBar extends StatelessWidget {
  final Function(String) onSend;
  final VoidCallback onShowOptions;
  const CustomMessageBar({
    super.key,
    required this.onSend,
    required this.onShowOptions,
    this.productDetails,
  });
  final ValueNotifier<List<ProductDetailsModel>?>? productDetails;

  @override
  Widget build(BuildContext context) {
    return MessageBar(
      productWidget: productDetails?.value != null
          ? (onPressed) => ValueListenableBuilder(
              valueListenable: productDetails!,
              builder: (context, value, child) {
                return ProductMessageBar(
                  productDetails: productDetails!.value!,
                  onPressed: () {
                    onPressed.call();
                    productDetails?.value = null;
                  },
                );
              },
            )
          : null,
      messageBarHintText: 'رسالة',
      backgroundSendIconColor: context.themeData.primaryColor,
      fillColor: context.isDark ? const Color(0xff273443) : AppColors.white,
      sendIcon: Icon(Icons.send, color: AppColors.white, size: 28.w),
      messageBarHintStyle: context.textTheme.bodyMedium!.copyWith(
        color: context.isDark ? AppColors.white : AppColors.black,
      ),
      messageBarTextStyle: context.textTheme.bodyMedium!.copyWith(
        color: context.isDark ? AppColors.white : AppColors.black,
      ),
      messageBarColor: Colors.transparent,
      contentPadding: EdgeInsets.symmetric(horizontal: defaultPadding.w, vertical: 7.h),
      paddingTextAndSendButton: context.locale.toString() == 'en'
          ? EdgeInsets.only(left: 4.w)
          : EdgeInsets.only(right: 4.w),
      onSend: (message) async => await onSend(message),
      sendButtonColor: context.themeData.primaryColor,
      actions: [
        Padding(
          padding: context.locale.toString() == 'ar'
              ? EdgeInsets.only(left: 4.w)
              : EdgeInsets.only(right: 4.w),
          child: IconButton(
            style: IconButton.styleFrom(backgroundColor: AppColors.kPrimaryColor),
            icon: Icon(AppIcons.cameraAddFill, color: Colors.white, size: 28.w),
            onPressed: onShowOptions,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../constants/assets_constants.dart';
import '../../theme/app_colors.dart';
import '../box_decoration.dart';
import '../custom_button.dart';
import 'animated_circle_dialog.dart';

class AnimationDialog {
  void showAnimationDialog({
    String? okText,
    String? cancelText,
    String? description,
    required String title,
    VoidCallback? cancelOnPress,
    VoidCallback? okOnPress,
    Color? okColor,
    Gradient? gradient,
    required BuildContext context,
    CustomDialogType? dialogType,
  }) {
    showGeneralDialog(
      context: context,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.5, end: 1.0).animate(animation),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.5, end: 1.0).animate(animation),
            child: Dialog(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double maxWidth = constraints.maxWidth;
                  double maxHeight = constraints.maxHeight;
                  bool isSmallDevice = maxHeight < 600;
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: maxHeight * 0.20,
                      minWidth: maxWidth * 0.9,
                      maxHeight: maxHeight * 0.7,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      child: Stack(
                        alignment: Alignment.topCenter,
                        clipBehavior: Clip.none,
                        children: [
                          _buildAnimatedCircleDialog(isSmallDevice, context, dialogType),
                          _buildDialogBody(
                            gradient: gradient,
                            maxHeight: maxHeight,
                            title: title,
                            context: context,
                            description: description,
                            okText: okText,
                            okColor: okColor,
                            cancelText: cancelText,
                            okOnPress: okOnPress,
                            cancelOnPress: cancelOnPress,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  SingleChildScrollView _buildDialogBody({
    required double maxHeight,
    required String title,
    required BuildContext context,
    String? description,
    String? okText,
    Color? okColor,
    String? cancelText,
    Gradient? gradient,
    VoidCallback? okOnPress,
    VoidCallback? cancelOnPress,
  }) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: maxHeight * 0.05),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.textTheme.titleLarge,
          ),
          SizedBox(height: 10.h),
          if (description != null)
            Text(
              description,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.customColors?.blackAndWhite,
                fontSize: 15.sp,
                height: 1.5,
              ),
            ),
          SizedBox(height: maxHeight * 0.04),
          bottomDialog(
            context: context,
            okText: okText,
            gradient: gradient,
            okColor: okColor,
            cancelText: cancelText,
            okOnPress: okOnPress,
            cancelOnPress: cancelOnPress,
          ),
        ],
      ),
    );
  }

  Transform _buildAnimatedCircleDialog(
      bool isSmallDevice, BuildContext context, CustomDialogType? dialogType) {
    return Transform.translate(
      offset: Offset(0, isSmallDevice ? -70.h : -60.h),
      child: CircleAvatar(
        radius: 50.h,
        backgroundColor: context.themeData.dialogTheme.backgroundColor,
        child: AnimatedCircleDialog(
          imageUri: _getCircleImageUri[dialogType] ?? ImagesConstants.failure,
          backgroundCircleColor: getBackgroundCircleColor[dialogType] ?? AppColors.kPrimaryColor,
        ),
      ),
    );
  }

  Row bottomDialog({
    String? okText,
    String? cancelText,
    VoidCallback? okOnPress,
    VoidCallback? cancelOnPress,
    Color? okColor,
    Gradient? gradient,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Expanded(
          child: CustomButton.warning(
            backgroundColor: okColor ?? context.themeData.primaryColor,
            buttonType: ButtonType.small,
            gradient: gradient ?? AppLinearGradient.errorGradient,
            elevation: 0,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              okOnPress?.call();
            },
            label: okText ?? 'موافق',
          ),
        ),
        if (okOnPress != null) SizedBox(width: 30.w),
        if (okOnPress != null)
          Expanded(
            child: CustomButton.small(
              elevation: 0,
              shadowColor: AppColors.emptyCardColor,
              backgroundColor: AppColors.emptyCardColor,
              labelStyle: context.textTheme.titleLarge,
              gradient: LinearGradient(
                colors: [
                  AppColors.emptyCardColor,
                  AppColors.emptyCardColor,
                ],
              ),
              onPressed: cancelOnPress ?? () => Navigator.of(context).pop(),
              label: cancelText ?? 'إلغاء',
            ),
          ),
      ],
    );
  }

  Map<CustomDialogType, Color> get getBackgroundCircleColor {
    return {
      CustomDialogType.error: AppColors.errorDeepColor,
      CustomDialogType.warning: AppColors.errorDeepColor,
      CustomDialogType.success: Colors.green,
      CustomDialogType.question: Colors.deepOrangeAccent,
    };
  }

  Map<CustomDialogType, String> get _getCircleImageUri {
    return {
      CustomDialogType.error: ImagesConstants.failure,
      CustomDialogType.warning: ImagesConstants.warning,
      CustomDialogType.success: ImagesConstants.success,
      CustomDialogType.question: ImagesConstants.question,
    };
  }
}

enum CustomDialogType {
  ///Dialog with warning amber type header
  warning,

  ///Dialog with error red type header
  error,

  ///Dialog with success green type header
  success,

  ///Dialog with question header
  question
}

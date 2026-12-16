import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../app.dart';
import '../theme/app_colors.dart';

class CustomToast {
  static _baseToast(
    String message,
    Color backgroundColor, {
    String? title,
    ContentType? contentType,
  }) {
    if (contentType == ContentType.success) {
      _onSuccess(title, message);
    } else {
      final snackBar = SnackBar(
        elevation: 0,
        duration: const Duration(seconds: 2),
        dismissDirection: DismissDirection.horizontal,
        behavior: SnackBarBehavior.fixed,
        backgroundColor: Colors.transparent,
        content: AwesomeSnackbarContent(
          title: title ?? '',
          message: message,
          contentType: contentType ?? ContentType.help,
        ),
      );

      ScaffoldMessenger.of(navigatorKey.currentContext!)
        ..hideCurrentSnackBar()
        ..showSnackBar(snackBar);
    }
  }

  static void _onSuccess(String? title, String message) {
    final materialBanner = MaterialBanner(
      elevation: 0,
      backgroundColor: Colors.transparent,
      forceActionsBelow: true,
      overflowAlignment: OverflowBarAlignment.end,
      content: AwesomeSnackbarContent(
        title: title ?? '',
        message: message,
        contentType: ContentType.success,
        inMaterialBanner: true,
      ),
      actions: const [SizedBox.shrink()],
    );

    ScaffoldMessenger.of(navigatorKey.currentContext!)
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(materialBanner);
  }

  static showErrorToast(String message, {String? title}) {
    return _baseToast(
      message,
      AppColors.errorColor,
      contentType: ContentType.failure,
      title: title ?? 'خطأ',
    );
  }

  static showSuccessToast(String message, {String? title}) {
    return _baseToast(
      message,
      AppColors.successColor,
      contentType: ContentType.success,
      title: title ?? 'تم بنجاح',
    );
  }

  static showDefaultToast(String message, {String? title}) {
    return _baseToast(
      message,
      AppColors.kPrimaryColor,
      contentType: ContentType.help,
      title: title ?? '',
    );
  }

  static showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      fontSize: 12,
      gravity: ToastGravity.CENTER,
      webPosition: 'center',
      webShowClose: true,
      timeInSecForIosWeb: 2,
      backgroundColor: AppColors.errorDeepColor,
      textColor: Colors.white,
      webBgColor: 'linear-gradient(to right, #B00017FF, #B00017FF)',
    );
  }
}

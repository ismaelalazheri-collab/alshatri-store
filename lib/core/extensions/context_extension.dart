import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:popover/popover.dart';

import '../theme/custom_colors.dart';
import '../widgets/animations/animation_dialog.dart';

extension ContextExtension<T> on BuildContext {
  ThemeData get themeData => Theme.of(this);
  Locale get locale => Localizations.localeOf(this);
  TextTheme get textTheme => themeData.textTheme;
  CustomColors? get customColors => themeData.extension<CustomColors>();
  Size get mediaQueryOf => MediaQuery.sizeOf(this);
  EdgeInsets get padding => MediaQuery.paddingOf(this);
  EdgeInsets get viewInsetsOf => MediaQuery.viewInsetsOf(this);
  double get height => mediaQueryOf.height;
  double get width => mediaQueryOf.width;
  bool get isSmallDevice => height < 700;
  bool get isIOS => Theme.of(this).platform == TargetPlatform.iOS;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get isTablet => mediaQueryOf.width < 1100 && mediaQueryOf.width >= 650;

  /// For make [CustomFocusedMenuHolder and showPopover] responsive must by add same height
  double get heightDialog => 50;
  void awesomeDialog({
    required String title,
    required BuildContext context,
    CustomDialogType? dialogType,
    Color? color,
    String? btnCancel,
    String? description,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    VoidCallback? btnCancelOnPress,
    bool? dismissOnBackKeyPress,
    Gradient? gradient,
  }) {
    AnimationDialog().showAnimationDialog(
      okOnPress: btnOkOnPress,
      okColor: color,
      cancelOnPress: btnCancelOnPress,
      dialogType: dialogType,
      context: context,
      title: title,
      gradient: gradient,
      description: description,
      cancelText: btnCancel,
      okText: btnOkText,
    );
  }

  void showSnackBar(String title, [bool isError = false]) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green,
        content: Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Future<void> showLoading({
    TextDirection? textDirection,
    double? progress,
    Widget? loadingWidget,
  }) async {
    return await showDialog<void>(
      context: this,
      barrierDismissible: false,
      builder: (_) {
        return Directionality(
          textDirection: textDirection ?? TextDirection.rtl,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) => false,
            child: FractionallySizedBox(
              heightFactor: 0.1,
              widthFactor: 0.2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  15.r,
                ),
                child: loadingWidget ??
                    ColoredBox(
                      color: themeData.cardColor,
                      child: Lottie.asset(
                        'assets/svg/loading_animation.json',
                      ),
                    ),
              ),
            ),
          ),
        );
      },
    );
  }

  void showDialogMassage({required Widget child, int lengthItems = 2}) {
    showPopover(
      context: this,
      bodyBuilder: (context) => child,
      transition: PopoverTransition.scale,
      direction: PopoverDirection.bottom,
      width: 200.w,
      height: heightDialog.h * lengthItems,
      arrowHeight: 15,
      arrowWidth: 30,
    );
  }

  hideLoading() => Navigator.of(this).pop();
}

extension LocaleExtension on Locale {
  bool get isArabic => languageCode == 'ar';
}

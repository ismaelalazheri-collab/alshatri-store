import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/router/routes_manager.dart';
import '../../../../core/theme/theme.dart';

class SwitchAuthViewsButton extends StatelessWidget {
  final String label;
  final String routeName;
  final String textButton;
  final VoidCallback? onTap;
  final bool comingFromSignInView;
  final bool disableTextButton;
  final TextDirection? textDirection;
  const SwitchAuthViewsButton({
    super.key,
    this.onTap,
    this.textDirection,
    required this.label,
    this.routeName = '',
    required this.textButton,
    this.disableTextButton = false,
    required this.comingFromSignInView,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: textDirection ?? TextDirection.rtl,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 10.w),
        Text(
          '$label ${context.locale.isArabic ? '؟' : '?'}',
          style: context.textTheme.bodyMedium?.copyWith(
            letterSpacing: -0.2,
            color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
          ),
        ),
        SizedBox(width: 5.w),
        InkWell(
          onTap: onTap ??
              (disableTextButton == true
                  ? null
                  : () {
                      if (routeName.isEmpty) {
                        AppRouter.unknownRouteScreen();
                      } else {
                        comingFromSignInView
                            ? Navigator.pushReplacementNamed(context, routeName)
                            : Navigator.pop(context);
                      }
                    }),
          child: Text(
            textButton,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.themeData.primaryColor.withValues(
                alpha: disableTextButton == true ? 0.5 : 1.0,
              ),
              fontFamily: defaultFontFamilyMedium,
            ),
          ),
        ),
      ],
    );
  }
}

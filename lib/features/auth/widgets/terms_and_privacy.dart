import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../setting/widgets/privacy_policy_widget.dart';
import '../../setting/widgets/terms_conditions_widget.dart';

class TermsAndPrivacyWidget extends StatelessWidget {
  const TermsAndPrivacyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'بتسجيل الدخول فإنك توافق على',
        style: context.textTheme.bodyMedium,
        children: [
          WidgetSpan(child: SizedBox(width: 5.w)),
          TextSpan(
            recognizer: TapGestureRecognizer()
              ..onTap = () => _goToTermsAndPrivacyPage(context, false),
            text: 'شروط الخدمة\n',
            style: context.textTheme.bodyMedium?.copyWith(
              fontFamily: defaultFontFamilyMedium,
              decoration: TextDecoration.underline,
              decorationThickness: 0.5,
              decorationColor: Colors.grey,
            ),
          ),
          TextSpan(
            text: 'و',
            style: context.textTheme.bodyMedium,
          ),
          WidgetSpan(child: SizedBox(width: 5.w)),
          TextSpan(
            text: 'سياسة الخصوصية',
            recognizer: TapGestureRecognizer()
              ..onTap = () => _goToTermsAndPrivacyPage(context, true),
            style: context.textTheme.bodyMedium?.copyWith(
              fontFamily: defaultFontFamilyMedium,
              decoration: TextDecoration.underline,
              decorationThickness: 0.5,
              decorationColor: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _goToTermsAndPrivacyPage(BuildContext context, bool goToPrivacyPage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: BaseAppBar(
            size: const Size.fromHeight(kToolbarHeight),
            title: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  goToPrivacyPage ? 'سياسة الخصوصية' : "شروط الخدمة",
                  style: context.textTheme.titleLarge?.copyWith(
                    fontSize: 25.sp,
                    color: context.themeData.primaryColor,
                  ),
                ),
                Text(
                  'تم التحديث في 2025/2/25',
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: defaultPadding.w,
                  vertical: defaultPadding.h,
                ),
                child:
                    goToPrivacyPage ? const PrivacyPolicyWidget() : const TermsConditionsWidget()),
          ),
        ),
      ),
    );
  }
}

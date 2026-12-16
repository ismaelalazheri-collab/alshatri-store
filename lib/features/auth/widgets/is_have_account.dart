import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/router/routes_constants.dart';
import '../../../core/theme/theme.dart';
import '../blocs/auth_cubit/auth_cubit.dart';

class IsHaveAccount extends StatelessWidget {
  const IsHaveAccount({super.key, required this.isSignIn});
  final bool isSignIn;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: !isSignIn ? 'هل لديك حساب بالفعل؟' : ' ليس لديك حساب؟',
                  style: context.textTheme.bodyMedium?.copyWith(
                    letterSpacing: -0.2,
                    color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
                  ),
                ),
                WidgetSpan(child: SizedBox(width: 5.w)),
                TextSpan(
                  text: isSignIn ? 'إنشاء حساب' : 'تسجيل الدخول',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.themeData.primaryColor,
                    fontFamily: defaultFontFamilyMedium,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      Navigator.pushReplacementNamed(
                        context,
                        isSignIn ? AppRoutesConstants.signUpView : AppRoutesConstants.signInView,
                      );
                    },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

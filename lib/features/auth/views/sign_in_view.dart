import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/auth/widgets/logo_with_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/router/routes_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../blocs/auth_cubit/auth_cubit.dart';
import '../widgets/auth_form.dart';
import '../widgets/is_have_account.dart';
import '../widgets/register_with_third_party.dart';
import '../widgets/sign_in_bloc_listener.dart';
import '../widgets/terms_and_privacy.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  late AuthCubit _authCubit;
  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit.get(context);
    _authCubit.initController();
  }

  @override
  void dispose() {
    _authCubit.disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SignInBlocListener(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SizedBox(height: context.height * 0.04),
                  const LogoWithTitle(title: 'تسجيل الدخول'),
                  RegisterWithThirdParty(
                    onTapGoogle: _authCubit.signInWithGoogle,
                    onTapApple: _authCubit.signInWithAppleAccount,
                  ),
                  SizedBox(height: context.height * 0.02),

                  const AuthForm(isSignUp: false),
                  SizedBox(height: context.height * 0.02),

                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutesConstants.forgotPasswordView,
                          arguments: true,
                        ),
                        borderRadius: BorderRadius.circular(15.r),
                        child: Text(
                          'نسيت كلمة المرور؟',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.textTheme.bodyMedium?.color,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 1.2),
                  CustomButton(onPressed: _authCubit.validateThenSignIn, label: 'تسجيل الدخول'),
                  const SizedBox(height: defaultPadding * 1.2),

                  const IsHaveAccount(isSignIn: true),
                  SizedBox(height: context.height * 0.02),
                  const TermsAndPrivacyWidget(),
                  SizedBox(height: context.height * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

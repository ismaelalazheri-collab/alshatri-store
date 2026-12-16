import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../blocs/auth_cubit/auth_cubit.dart';
import '../widgets/auth_form.dart';
import '../widgets/is_have_account.dart';
import '../widgets/logo_with_title.dart';
import '../widgets/register_with_third_party.dart';
import '../widgets/sign_up_bloc_listener.dart';
import '../widgets/terms_and_privacy.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.comingFromHome});
  final bool? comingFromHome;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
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
      appBar: widget.comingFromHome == true
          ? const BaseAppBar(size: Size.fromHeight(kToolbarHeight))
          : null,
      body: SafeArea(
        bottom: false,
        child: SignUpBlocListener(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const LogoWithTitle(title: 'إنشاء حساب'),
                  SizedBox(height: context.height * 0.02),
                  RegisterWithThirdParty(
                    onTapGoogle: _authCubit.signInWithGoogle,
                    onTapApple: _authCubit.signInWithAppleAccount,
                  ),
                  const SizedBox(height: defaultPadding * 1.2),
                  const AuthForm(isSignUp: true),
                  const SizedBox(height: defaultPadding * 1.2),

                  CustomButton(onPressed: _authCubit.validateThenSignUp, label: 'إنشاء حساب'),

                  SizedBox(height: context.height * 0.04),
                  const IsHaveAccount(isSignIn: false),
                  SizedBox(height: context.height * 0.02),
                  const TermsAndPrivacyWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

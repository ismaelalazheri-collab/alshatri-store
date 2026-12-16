import 'package:flutter/material.dart' as material;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../blocs/auth_cubit/auth_cubit.dart';
import '../widgets/forgot_password/forgot_password_bloc_listener.dart';
import '../widgets/forgot_password/forgot_password_form.dart';
import '../widgets/forgot_password/switch_auth_views_button.dart';
import '../widgets/small_circles_auth_background.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key, this.comingFromSignInView = true});
  final bool comingFromSignInView;
  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  late AuthCubit _authCubit;
  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit.get(context);
    _authCubit.emailController = TextEditingController();
  }

  @override
  void dispose() {
    _authCubit.emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SmallCirclesAuthBackground(
        child: SafeArea(
          child: Container(
            constraints: BoxConstraints(minWidth: 180.h, maxWidth: 600.w),
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            height: context.height,
            width: context.width,
            child: ForgotPasswordBlocListener(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  children: [
                    SizedBox(height: context.height * 0.35),
                    Text(
                      'نسيت كلمة المرور؟',
                      style: context.textTheme.titleMedium?.copyWith(
                        color: context.customColors?.blackAndWhite?.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: defaultPadding * .2),
                    Text(
                      'لا تقلق! يحدث ذلك. الرجاء إدخال \n عنوان بريدك الإلكتروني المرتبط بحسابك',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: defaultPadding * 2),
                    ForgotPasswordForm(
                      emailController: _authCubit.emailController,
                    ),
                    const SizedBox(height: defaultPadding * 1.2),
                    CustomButton(
                      label: 'إرسال',
                      onPressed: _authCubit.validateThenDoSendEmail,
                    ),
                    const SizedBox(height: defaultPadding * 2),
                    SwitchAuthViewsButton(
                      comingFromSignInView: widget.comingFromSignInView,
                      textDirection: material.TextDirection.rtl,
                      routeName: AppRoutesConstants.signInView,
                      label: 'اتذكر كلمة المرور؟',
                      textButton: widget.comingFromSignInView ? 'تسجيل الدخول' : "رجوع",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

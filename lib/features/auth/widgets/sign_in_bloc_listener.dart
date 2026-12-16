import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/widgets/animations/animation_dialog.dart';
import '../blocs/auth_cubit/auth_cubit.dart';

class SignInBlocListener extends StatelessWidget {
  const SignInBlocListener({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is SignInLoading ||
          current is SignInError ||
          current is SignInSuccess ||
          current is NavigateToNavigatorBar ||
          current is NavigateToUserInfo ||
          current is RegisterWithGoogleOrAppleLoading ||
          current is RegisterWithGoogleOrAppleError,
      listener: (context, state) async {
        _signInListener(state, context);
        _registerWithGoogleListener(state, context);
      },
      child: child,
    );
  }

  void _signInListener(AuthState state, BuildContext context) {
    if (state is SignInLoading) {
      context.showLoading();
    } else if (state is SignInSuccess) {
      context.hideLoading();
      getIt.get<UserHelper>().saveUserLoggedIn(true);
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutesConstants.navigationBarView,
        (route) => false,
      );
    } else if (state is NavigateToUserInfo) {
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutesConstants.userInfoView,
          (route) => false,
        );
      }
    } else if (state is SignInError) {
      context.hideLoading();
      context.awesomeDialog(
        context: context,
        title: state.error,
        dialogType: CustomDialogType.error,
      );
    }
  }

  void _registerWithGoogleListener(AuthState state, BuildContext context) async {
    if (state is RegisterWithGoogleOrAppleLoading) {
      context.showLoading();
    } else if (state is RegisterWithGoogleOrAppleError) {
      context.hideLoading();
      context.awesomeDialog(
        context: context,
        title: state.error,
        dialogType: CustomDialogType.error,
      );
    } else if (state is NavigateToNavigatorBar) {
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutesConstants.navigationBarView,
          (route) => false,
        );
      }
    } else if (state is NavigateToUserInfo) {
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutesConstants.userInfoView,
          (route) => false,
        );
      }
    }
  }
}

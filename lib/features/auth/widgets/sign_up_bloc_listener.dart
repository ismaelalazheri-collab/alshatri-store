import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/router/routes_constants.dart';
import '../../../core/widgets/animations/animation_dialog.dart';
import '../blocs/auth_cubit/auth_cubit.dart';

class SignUpBlocListener extends StatelessWidget {
  const SignUpBlocListener({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is SignUpLoading ||
          current is SignUpError ||
          current is SignUpSuccess ||
          current is NavigateToNavigatorBar ||
          current is NavigateToUserInfo ||
          current is RegisterWithGoogleOrAppleLoading ||
          current is RegisterWithGoogleOrAppleError,
      listener: (context, state) {
        _signUpListener(state, context);
        _signUpWithGoogleListener(state, context);
      },
      child: child,
    );
  }

  void _signUpWithGoogleListener(AuthState state, BuildContext context) async {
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

  void _signUpListener(AuthState state, BuildContext context) {
    if (state is SignUpLoading) {
      context.showLoading();
    } else if (state is SignUpError) {
      context.hideLoading();
      context.awesomeDialog(
        context: context,
        title: state.error,
        dialogType: CustomDialogType.error,
      );
    } else if (state is SignUpSuccess) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutesConstants.userInfoView,
        (route) => false,
      );
    }
  }
}

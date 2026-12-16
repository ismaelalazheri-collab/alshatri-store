import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/animations/animation_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class IsUserRegistered {
  final BuildContext context;
  final VoidCallback onTap;

  IsUserRegistered({required this.context, required this.onTap}) {
    _call();
  }
  void _call() {
    if (FirebaseAuth.instance.currentUser == null ||
        FirebaseAuth.instance.currentUser?.isAnonymous == true ||
        getIt.get<UserHelper>().isUserLoggedIn() == false) {
      context.awesomeDialog(
        dialogType: CustomDialogType.question,
        color: AppColors.kPrimaryColor,
        title: 'يرجى التسجيل',
        description: 'يرجى التسجيل لتتمكن من استخدام هذه الميزة',
        btnOkText: 'تسجيل حساب',
        context: context,
        btnOkOnPress: () {
          Navigator.pushNamed(context, AppRoutesConstants.signUpView, arguments: true);
        },
      );
    } else {
      onTap();
    }
  }
}

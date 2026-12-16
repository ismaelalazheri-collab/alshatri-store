import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';

import '../../../core/helpers/helper_shared_preferences.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../home/cubit/home_cubit.dart';
import '../cubit/profile_cubit.dart';

class EnterPasswordToConformDeleteAccount extends StatefulWidget {
  const EnterPasswordToConformDeleteAccount({super.key});
  @override
  State<EnterPasswordToConformDeleteAccount> createState() =>
      _EnterPasswordToConformDeleteAccountState();
}

class _EnterPasswordToConformDeleteAccountState extends State<EnterPasswordToConformDeleteAccount> {
  late TextEditingController _passwordController;
  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  bool obscureText = true;
  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          current is DeleteAccountLoadingState ||
          current is DeleteAccountSuccessState ||
          current is DeleteAccountErrorState,
      listener: (context, state) {
        if (state is DeleteAccountLoadingState) {
          context.showLoading();
        } else if (state is DeleteAccountSuccessState) {
          context.hideLoading();
          context.read<HomeCubit>().selectedIndex = 0;
          HelperSharedPreferences.clear().whenComplete(() {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutesConstants.signUpView,
                (route) => false,
              );
            }
          });
        } else if (state is DeleteAccountErrorState) {
          context.hideLoading();
          CustomToast.showErrorToast(state.error);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          StatefulBuilder(
            builder: (context, setState) {
              return CustomTextFormField(
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                prefixIcon: Icon(Icons.lock, color: AppColors.kPrimaryColor),
                obscureText: obscureText,
                suffixIcon: GestureDetector(
                  onTap: () => setState(() => obscureText = !obscureText),
                  child: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    color: obscureText
                        ? AppColors.iconColor.withValues(alpha: 0.5)
                        : AppColors.kPrimaryColor.withValues(alpha: 0.6),
                  ),
                ),
                hintText: 'كلمة المرور',
                maxLength: 32,
                controller: _passwordController,
              );
            },
          ),
          SizedBox(height: defaultPadding.h * 3),
          CustomButton.warning(
            onPressed: () => onConformDeleteAccount(context),
            label: 'حذف',
          )
        ],
      ),
    );
  }

  void onConformDeleteAccount(BuildContext context) {
    if (_passwordController.text.isEmpty) {
      CustomToast.showErrorToast('كلمة المرور لا يمكن أن تكون فارغة');
    } else if (_passwordController.text.length < 6) {
      CustomToast.showErrorToast('يجب أن تحتوي كلمة المرور على ٦ أحرف على الأقل');
    } else {
      context.read<ProfileCubit>().deleteMyAccount(
            userType: getIt.get<UserHelper>().getAccountType(),
            password: _passwordController.text.trim(),
          );
    }
  }
}

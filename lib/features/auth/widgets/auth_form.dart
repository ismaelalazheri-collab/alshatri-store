import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/custom_shader_mask.dart';
import '../blocs/auth_cubit/auth_cubit.dart';

class AuthForm extends StatelessWidget {
  const AuthForm({super.key, required this.isSignUp});
  final bool isSignUp;
  static bool obscureText = true;
  static bool rememberMe = false;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSignUp)
            Padding(
              padding: const EdgeInsets.only(
                bottom: defaultPadding * 1.2,
              ),
              child: CustomTextFormField(
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.name,
                hintStyle: context.textTheme.bodyMedium,
                autofillHints: const [AutofillHints.name],
                icon: AppIcons.personFilled,
                hintText: 'اسم المستخدم',
                maxLength: 32,
                controller: AuthCubit.get(context).usernameController,
              ),
            ),
          CustomTextFormField(
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            icon: AppIcons.emailFille,
            hintStyle: context.textTheme.bodyMedium,
            hintText: 'البريد إلكتروني',
            maxLength: 32,
            controller: AuthCubit.get(context).emailController,
          ),
          const SizedBox(height: defaultPadding * 1.2),
          StatefulBuilder(
            builder: (context, setState) {
              return CustomTextFormField(
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                prefixIcon: CustomShaderMask(
                  iconGradient: AppLinearGradient.gradient,
                  child: Icon(
                    Icons.lock,
                    color: AppColors.kPrimaryColor,
                  ),
                ),
                obscureText: obscureText,
                suffixIcon: GestureDetector(
                  onTap: () => setState(() => obscureText = !obscureText),
                  child: Icon(
                    obscureText ? Icons.visibility : Icons.visibility_off,
                    color:
                        !obscureText ? AppColors.kPrimaryColor : Colors.grey.withValues(alpha: 0.4),
                  ),
                ),
                hintStyle: context.textTheme.bodyMedium,
                hintText: 'كلمة المرور',
                maxLength: 32,
                controller: AuthCubit.get(context).passwordController,
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';

import '../../../../core/constants/app_icons.dart';


class ForgotPasswordForm extends StatelessWidget {
  const ForgotPasswordForm({super.key, required this.emailController});
  final TextEditingController emailController;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextFormField(
            maxLength: 32,
            icon: AppIcons.emailFille,
            controller: emailController,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.emailAddress,
            hintStyle: context.textTheme.bodyMedium,
            autofillHints: const [AutofillHints.email],
            hintText: 'أدخل بريدك الإلكتروني',
          ),
        ],
      ),
    );
  }
}

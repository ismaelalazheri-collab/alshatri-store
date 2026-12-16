import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/custom_text_form_field.dart';

class UsernameForm extends StatelessWidget {
  const UsernameForm({super.key, required this.usernameController});
  final TextEditingController usernameController;
  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.name,
      hintStyle: context.textTheme.bodyMedium,
      autofillHints: const [AutofillHints.name],
      icon: AppIcons.personFilled,
      hintText: 'اسم المستخدم',
      maxLength: 32,
      controller: usernameController,
    );
  }
}

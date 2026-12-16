import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';
import 'package:building_materials/features/setting/data/profile_model.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/image/select_image_cubit/select_image_cubit.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_shader_mask.dart';
import '../../auth/widgets/user_info/add_profile_image.dart';
import '../../auth/widgets/user_info/phone_number/phone_number_form.dart';
import 'update_profile_bloc_listener.dart';

class EditProfileViewBody extends StatelessWidget {
  const EditProfileViewBody({
    super.key,
    required this.profile,
    required this.formKey,
    required this.phoneFormKey,
    required this.usernameController,
    required this.emailController,
    required this.phoneController,
    required this.countryCodeController,
    required this.onPressed,
  });
  final ProfileModel profile;
  final GlobalKey<FormState> formKey;
  final GlobalKey<FormState> phoneFormKey;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController countryCodeController;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return UpdateProfileBlocListener(
      child: Form(
        key: formKey,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: defaultPadding.w,
            vertical: defaultPadding.h,
          ),
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Material(
                    child: BlocProvider.value(
                      value: context.read<SelectImageCubit>(),
                      child: const AddProfileImage(),
                    ),
                  ),
                  SizedBox(height: defaultPadding.h * 1.5),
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
                      controller: usernameController,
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
                    controller: emailController,
                  ),
                  SizedBox(height: defaultPadding.h),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutesConstants.forgotPasswordView,
                      arguments: false,
                    ),
                    child: Container(
                      alignment: AlignmentDirectional.centerStart,
                      height: 52.h,
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      decoration: BoxDecoration(
                        color: context.customColors?.formColor,
                        border: Border.all(color: AppColors.grey.withValues(alpha: 0.1)),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          CustomShaderMask(
                            iconGradient: AppLinearGradient.gradient,
                            child: const Icon(
                              AppIcons.passwordResetFill,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            child: Text(
                              'نسيت كلمة المرور؟',
                              style: context.textTheme.bodyMedium,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: defaultPadding.h),
                  PhoneNumberForm(
                    phoneFormKey: phoneFormKey,
                    phoneController: phoneController,
                    countryCodeController: countryCodeController,
                  ),
                  SizedBox(height: defaultPadding.h * 3),
                  CustomButton(
                    label: 'حفظ',
                    onPressed: onPressed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart' show countries;
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../../../core/theme/app_colors.dart';

class PhoneNumberForm extends StatelessWidget {
  const PhoneNumberForm({
    super.key,
    required this.phoneFormKey,
    required this.phoneController,
    required this.countryCodeController,
  });
  final GlobalKey<FormState> phoneFormKey;
  final TextEditingController phoneController;
  final TextEditingController countryCodeController;

  @override
  Widget build(BuildContext context) {
    final countryCode = countries.firstWhere(
      (country) => country.dialCode == countryCodeController.text.split('+').last,
      orElse: () => countries.first,
    );
    double borderRadius = 10;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: phoneFormKey,
        child: IntlPhoneField(
          flagsButtonPadding: EdgeInsets.zero,
          focusNode: FocusNode(),
          controller: phoneController,
          textAlign: TextAlign.start,
          cursorColor: context.themeData.primaryColor,
          flagsButtonMargin: EdgeInsets.only(
            left: context.locale.isArabic ? 0 : 5.w,
            right: context.locale.isArabic ? 5.w : 0,
          ),
          decoration: customInputDecoration(context, borderRadius, 'رقم الهاتف'),
          invalidNumberMessage: 'رقم الهاتف غير صالح',
          autovalidateMode: AutovalidateMode.disabled,
          keyboardType: TextInputType.phone,
          initialCountryCode: !countryCodeController.text.isEmptyOrNull ? countryCode.code : 'SA',
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          pickerDialogStyle: PickerDialogStyle(
            countryNameStyle: context.textTheme.titleSmall,
            countryCodeStyle: context.textTheme.bodyLarge,
            searchFieldInputDecoration: customInputDecoration(context, 5, 'البحث عن الدولة'),
          ),
          languageCode: context.locale.languageCode,
          onCountryChanged: (value) {
            countryCodeController.text = '+${value.dialCode}';
          },
          onChanged: (value) {
            countryCodeController.text = value.countryCode;
          },
          validator: (value) {
            if (value?.number.isEmptyOrNull == true) return 'رقم الهاتف لا يمكن أن يكون فارغًا';

            return null;
          },
        ),
      ),
    );
  }

  InputDecoration customInputDecoration(
    BuildContext context,
    double borderRadius,
    String title,
  ) {
    return InputDecoration(
      constraints: BoxConstraints(maxHeight: 70.h),
      fillColor: context.customColors?.formColor,
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
      border: const OutlineInputBorder(),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.errorDeepColor),
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.grey.withValues(alpha: 0.1),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.grey.withValues(alpha: 0.1),
        ),
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
      hintText: title,
      hintStyle: context.textTheme.titleLarge?.copyWith(
        fontSize: 14.sp,
        color: context.isDark ? AppColors.white : AppColors.black.withValues(alpha: 0.7),
      ),
    );
  }
}

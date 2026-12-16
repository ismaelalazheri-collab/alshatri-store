import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'custom_text_form_field.dart';

class SimpleFormField extends StatelessWidget {
  const SimpleFormField({
    super.key,
    this.keyboardType,
    this.autovalidateMode,
    this.suffixWidget,
    this.textInputAction,
    required this.hintText,
    this.validator,
    this.fillColor,
    this.autofocus,
    this.borderColor,
    this.maxLines,
    this.onChanged,
    this.prefixIcon,
    this.padding,
    required this.productController,
    this.maxLength,
  });
  final TextEditingController productController;
  final String hintText;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final Widget? suffixWidget;
  final Widget? prefixIcon;
  final int? maxLength;
  final int? maxLines;
  final bool? autofocus;
  final Color? fillColor;
  final Color? borderColor;
  final void Function(String)? onChanged;
  final EdgeInsetsGeometry? padding;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: CustomTextFormField(
        fillColor: fillColor,
        borderColor: borderColor,
        autovalidateMode: autovalidateMode,
        suffixIcon: suffixWidget != null
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: suffixWidget,
              )
            : null,
        textInputAction: textInputAction ?? TextInputAction.next,
        keyboardType: keyboardType ?? TextInputType.name,
        padding: padding ?? EdgeInsets.symmetric(horizontal: 15.w),
        controller: productController,
        prefixIcon: prefixIcon,
        autoFocus: autofocus,
        onChanged: onChanged,
        maxLines: maxLines,

        prefixIconConstraints: prefixIcon != null
            ? BoxConstraints.loose(const Size.fromHeight(35))
            : null,
        suffixIconConstraints: suffixWidget != null
            ? BoxConstraints.loose(const Size.fromHeight(20))
            : null,
        inputFormatters: manageTypeFormat(),
        hintText: hintText,
        maxLength: maxLength,
        validator: validator,
      ),
    );
  }

  List<TextInputFormatter>? manageTypeFormat() {
    return keyboardType == TextInputType.number || keyboardType == TextInputType.phone
        ? [FilteringTextInputFormatter.digitsOnly]
        : null;
  }
}

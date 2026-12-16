import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../theme/app_colors.dart';
import 'box_decoration.dart';
import 'custom_shader_mask.dart';

class CustomTextFormField extends StatelessWidget {
  final IconData? icon;
  final int? maxLength;
  final int? maxLines;
  final bool obscureText;
  final String hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextAlign textAlign;
  final TextStyle? hintStyle;
  final void Function()? onTap;
  final TextStyle? textFieldStyle;
  final EdgeInsetsGeometry? padding;
  final bool transparentBackgroundColor;
  final TextEditingController? controller;
  final void Function(String)? onChanged;
  final TextAlignVertical textAlignVertical;
  final BoxConstraints? prefixIconConstraints;
  final BoxConstraints? suffixIconConstraints;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool? autoFocus;
  final FocusNode? focusNode;
  final Color? fillColor;
  final Color? borderColor;
  final Function(String value)? onFieldSubmitted;
  final BorderRadius? borderRadius;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final InputBorder? enabledBorder;
  final AutovalidateMode? autovalidateMode;

  const CustomTextFormField({
    this.textAlignVertical = TextAlignVertical.center,
    this.transparentBackgroundColor = false,
    this.textAlign = TextAlign.start,
    this.focusNode,
    this.autovalidateMode,
    this.keyboardType = TextInputType.name,
    this.textInputAction = TextInputAction.done,
    super.key,
    this.autofillHints,
    this.prefixIconConstraints,
    this.suffixIconConstraints,
    required this.hintText,
    this.obscureText = false,
     this.maxLength,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.textFieldStyle,
    this.maxLines = 1,
    this.borderRadius,
    this.enabledBorder,
    this.borderColor,
    this.controller,
    this.suffixIcon,
    this.prefixIcon,
    this.hintStyle,
    this.onChanged,
    this.autoFocus,
    this.validator,
    this.fillColor,
    this.padding,
    this.onTap,
    this.icon,
  });
  @override
  Widget build(BuildContext context) {
    double borderRadiusValue = 10;
    return TextFormField(
      autovalidateMode: autovalidateMode,
      validator: validator,
      autocorrect: false,
      focusNode: focusNode,
      onTapOutside: (event) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      autofocus: autoFocus ?? false,
      autofillHints: autofillHints ?? [AutofillHints.email],
      textInputAction: textInputAction,
      onTap: onTap,
      inputFormatters: inputFormatters,
      controller: controller,
      textAlign: textAlign,
      maxLines: maxLines,
      textAlignVertical: textAlignVertical,
      cursorColor: context.themeData.primaryColor,
      onChanged: onChanged,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLength: maxLength,
      onFieldSubmitted: onFieldSubmitted,
      style: textFieldStyle ?? context.textTheme.bodyMedium,
      decoration: InputDecoration(
        filled: !transparentBackgroundColor,
        contentPadding: padding ?? EdgeInsets.symmetric(vertical: 13.h),
        counterText: '',
        fillColor: fillColor ?? context.customColors?.formColor,
        suffixIconConstraints: suffixIconConstraints,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon ??
            (icon == null
                ? null
                : CustomShaderMask(
                    iconGradient: AppLinearGradient.gradient,
                    child: Icon(icon),
                  )),
        hintText: hintText,
        prefixIconConstraints: prefixIconConstraints,
        hintStyle: hintStyle ?? context.textTheme.bodyMedium,
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(borderRadiusValue.r),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.errorDeepColor),
          borderRadius: borderRadius ?? BorderRadius.circular(borderRadiusValue.r),
        ),
        errorStyle: const TextStyle(height: 1),
        enabledBorder: enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: AppColors.grey.withValues(alpha: 0.1),
                width: 1,
              ),
              borderRadius: borderRadius ?? BorderRadius.circular(borderRadiusValue.r),
            ),
        focusedBorder: enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: borderColor ?? AppColors.kPrimaryColor,
              ),
              borderRadius: borderRadius ?? BorderRadius.circular(borderRadiusValue.r),
            ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

@immutable
class CustomColors extends ThemeExtension<CustomColors> {
  const CustomColors({
    required this.selectedRowColor,
    required this.backgroundColorCircle,
    required this.backgroundTextField,
    required this.authButtonColor,
    required this.smoothTextColor,
    required this.blackAndWhite,
    required this.whiteAndBlack,
    required this.dividerColor,
    required this.formColor,
    required this.primaryColor,
    required this.iconPrimaryColor,
    required this.bottomSheetColor,
  });
  final Color? selectedRowColor;
  final Color? authButtonColor;
  final Color? blackAndWhite;
  final Color? whiteAndBlack;
  final Color? dividerColor;
  final Color? formColor;
  final Color? smoothTextColor;
  final Color? iconPrimaryColor;
  final Color? bottomSheetColor;
  final Color? backgroundColorCircle;
  final Color? primaryColor;
  final Color? backgroundTextField;
  @override
  CustomColors copyWith({
    Color? selectedRowColor,
    Color? blackAndWhite,
    Color? whiteAndBlack,
    Color? authButtonColor,
    Color? dividerColor,
    Color? smoothTextColor,
    Color? bottomSheetColor,
    Color? backgroundColorCircle,
  }) {
    return CustomColors(
      formColor: formColor,
      primaryColor: primaryColor,
      dividerColor: dividerColor,
      blackAndWhite: blackAndWhite,
      whiteAndBlack: whiteAndBlack,
      iconPrimaryColor: iconPrimaryColor,
      smoothTextColor: smoothTextColor,
      authButtonColor: authButtonColor,
      bottomSheetColor: bottomSheetColor,
      selectedRowColor: selectedRowColor,
      backgroundTextField: backgroundTextField,
      backgroundColorCircle: backgroundColorCircle,
    );
  }

  @override
  CustomColors lerp(CustomColors? other, double t) {
    if (other is! CustomColors) {
      return this;
    }
    return CustomColors(
      smoothTextColor: Color.lerp(smoothTextColor, other.smoothTextColor, t),
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t),
      formColor: Color.lerp(formColor, other.formColor, t),
      iconPrimaryColor: Color.lerp(iconPrimaryColor, other.iconPrimaryColor, t),
      backgroundTextField: Color.lerp(backgroundTextField, other.backgroundTextField, t),
      whiteAndBlack: Color.lerp(whiteAndBlack, other.whiteAndBlack, t),
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t),
      bottomSheetColor: Color.lerp(bottomSheetColor, other.bottomSheetColor, t),
      backgroundColorCircle: Color.lerp(backgroundColorCircle, other.backgroundColorCircle, t),
      blackAndWhite: Color.lerp(blackAndWhite, other.blackAndWhite, t),
      authButtonColor: Color.lerp(authButtonColor, other.authButtonColor, t),
      selectedRowColor: Color.lerp(selectedRowColor, other.selectedRowColor, t),
    );
  }

  @override
  String toString() => 'CustomColors(selectedRowColor: $selectedRowColor)';
}

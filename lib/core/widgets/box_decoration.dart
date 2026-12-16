import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/color_hex.dart';

class AppLinearGradient {
  static Gradient gradient = LinearGradient(
    colors: [AppColors.kPrimaryColor, AppColors.secondPrimaryColor],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
  static Gradient newGradient = LinearGradient(
    colors: [HexColor("#1F252B"), HexColor("#18111A")],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static Gradient appBarClipperGradient = LinearGradient(
    colors: [HexColor("#36404a"), HexColor("#39283e")],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static Gradient gradientButton = LinearGradient(
    colors: [AppColors.kPrimaryColor, AppColors.secondPrimaryColor],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static Gradient iconGradient = LinearGradient(
    colors: [AppColors.kPrimaryColor, AppColors.secondPrimaryColor.withValues(alpha: 0.6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Gradient errorGradient = LinearGradient(
    colors: [AppColors.errorDeepColor, AppColors.errorColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Gradient gradientNormalButton(BuildContext context) {
    return LinearGradient(
      colors: context.isDark
          ? [context.themeData.cardColor, context.themeData.cardColor]
          : [AppColors.emptyCardColor, AppColors.emptyCardColor],
    );
  }
}

class AppBoxShadow {
  static BoxShadow cardShadow = BoxShadow(
    blurRadius: 10,
    color: Colors.grey.withValues(alpha: 0.25),
    offset: const Offset(0, 5),
  );
}

class AppBorder {
  static Border border(BuildContext context) =>
      Border.all(color: context.customColors!.blackAndWhite!.withValues(alpha: 0.1));
}

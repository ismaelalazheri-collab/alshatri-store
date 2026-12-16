import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'custom_colors.dart';

const double kContentFontSize = 16.0;
const double viewPadding = 20.0;
const double defaultPadding = 20;
const int bottomBarMinHeight = 80;
const double defaultIconSize = 26;
const double defaultBorderRadius = 10;

const String defaultFontFamily = 'IBM Plex Sans Arabic';
const String defaultFontFamilyMedium = 'IBM Plex Sans Arabic Medium';
const String defaultFontFamilySemiBold = 'IBM Plex Sans Arabic SemiBold';

ThemeData lightTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  textButtonTheme: TextButtonThemeData(
    style: ButtonStyle(iconColor: WidgetStatePropertyAll(Colors.grey[400])),
  ),
  radioTheme: RadioThemeData(fillColor: WidgetStatePropertyAll(Colors.grey[400])),
  iconTheme: IconThemeData(color: Colors.grey[400], size: 30),
  appBarTheme: AppBarTheme(
    systemOverlayStyle: lightSystemUiOverlayStyle,
    iconTheme: IconThemeData(color: Colors.grey[400]),
    backgroundColor: AppColors.background,
  ),
  iconButtonTheme: IconButtonThemeData(
    style: ButtonStyle(
      iconSize: const WidgetStatePropertyAll(30),
      iconColor: WidgetStatePropertyAll(Colors.grey[400]),
    ),
  ),
  bottomAppBarTheme: BottomAppBarThemeData(color: AppColors.background),
  fontFamily: defaultFontFamily,
  primaryColor: AppColors.kPrimaryColor,
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  ),
  unselectedWidgetColor: Colors.grey[300],
  canvasColor: AppColors.background,
  scaffoldBackgroundColor: AppColors.background,
  dividerColor: Colors.grey[300],
  bottomSheetTheme: BottomSheetThemeData(
    dragHandleColor: AppColors.black,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
    backgroundColor: Colors.white,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  ),
  highlightColor: Colors.black.withValues(alpha: 0.1),
  splashColor: Colors.black.withValues(alpha: 0.1),
  textTheme: TextTheme(
    titleLarge: TextStyle(
      color: AppColors.black,
      fontSize: 18.sp,
      fontFamily: defaultFontFamilySemiBold,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      color: AppColors.black,
      fontSize: 14.sp,
      fontFamily: defaultFontFamilyMedium,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: TextStyle(
      color: AppColors.black,
      fontSize: 16.sp,
      fontFamily: defaultFontFamilyMedium,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      color: AppColors.gray800,
      fontFamily: defaultFontFamily,
      fontSize: 16.5.sp,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: TextStyle(
      color: AppColors.gray800,
      fontSize: 16.sp,
      fontFamily: defaultFontFamily,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      color: const Color(0xFF95979A),
      fontFamily: defaultFontFamily,
      fontSize: 13.sp,
      fontWeight: FontWeight.w400,
    ),
    displayLarge: TextStyle(
      fontSize: 16.sp,
      height: 1.5,
      color: const Color(0xff6f85d5),
      fontWeight: FontWeight.bold,
    ),
    displayMedium: TextStyle(fontSize: 16.sp, height: 1.5, color: Colors.white),
    labelLarge: TextStyle(fontSize: 14.sp, color: const Color(0xff6f85d5), height: 1),
    headlineLarge: TextStyle(
      color: AppColors.gray800,
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      fontFamily: defaultFontFamilyMedium,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all<double>(0.0),
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.kPrimaryColor.withValues(alpha: 0.7);
        }
        return AppColors.kPrimaryColor;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        return (states.contains(WidgetState.disabled)) ? Colors.white30 : Colors.lightBlue[100];
      }),
      textStyle: WidgetStateProperty.all<TextStyle>(
        const TextStyle(
          fontFamily: defaultFontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          height: 1,
        ),
      ),
      overlayColor: WidgetStateProperty.all<Color>(Colors.white24),
    ),
  ),
  scrollbarTheme: ScrollbarThemeData(
    radius: const Radius.circular(5),
    thumbColor: WidgetStateProperty.all(Colors.grey[300]),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey.withValues(alpha: 0.1),
    prefixIconColor: AppColors.iconColor,
    suffixIconColor: AppColors.iconColor,
    hintStyle: const TextStyle(color: Colors.grey),
  ),
  cardColor: AppColors.white,
  colorScheme: ColorScheme.fromSwatch().copyWith(
    secondary: const Color(0xff6f85d5),
    brightness: Brightness.light,
    outline: const Color(0xff6f85d5),
  ),
  extensions: <ThemeExtension<dynamic>>[
    CustomColors(
      primaryColor: AppColors.kPrimaryColor,
      formColor: Colors.grey.withValues(alpha: 0.1),
      smoothTextColor: const Color(0xFF253840),
      dividerColor: Colors.black.withAlpha(50),
      authButtonColor: AppColors.kPrimaryColor,
      iconPrimaryColor: AppColors.kPrimaryColor,
      blackAndWhite: AppColors.black,
      whiteAndBlack: AppColors.white,
      selectedRowColor: const Color(0xffB3B3FF),
      backgroundColorCircle: Colors.white,
      backgroundTextField: Colors.white,
      bottomSheetColor: AppColors.white,
    ),
  ],
);

ThemeData darkTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  appBarTheme: AppBarTheme(
    systemOverlayStyle: darkSystemUiOverlayStyle,
    backgroundColor: AppColors.darkModeBackground,
    iconTheme: IconThemeData(color: AppColors.iconColor),
  ),
  bottomAppBarTheme: BottomAppBarThemeData(color: AppColors.darkModeBackground),
  textButtonTheme: TextButtonThemeData(
    style: ButtonStyle(
      iconColor: WidgetStatePropertyAll(AppColors.kPrimaryColor.withValues(alpha: 0.5)),
    ),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: ButtonStyle(
      iconSize: const WidgetStatePropertyAll(30),
      iconColor: WidgetStatePropertyAll(AppColors.kPrimaryColor400),
    ),
  ),
  fontFamily: defaultFontFamily,
  primaryColor: AppColors.kPrimaryColor,
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  ),
  canvasColor: AppColors.darkModeBackground,
  scaffoldBackgroundColor: AppColors.darkModeBackground,
  dividerColor: const Color(0xff3C387B),
  iconTheme: IconThemeData(color: AppColors.kPrimaryColor400, size: 30),
  unselectedWidgetColor: Colors.grey[300],
  inputDecorationTheme: InputDecorationTheme(
    fillColor: AppColors.cardDarkBackgroundColor,
    prefixIconColor: AppColors.iconColor,
    suffixIconColor: AppColors.iconColor,
    filled: true,
    hintStyle: const TextStyle(color: Colors.white38),
  ),
  textTheme: TextTheme(
    titleLarge: TextStyle(
      color: AppColors.white,
      fontSize: 18.sp,
      fontFamily: defaultFontFamilySemiBold,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      color: AppColors.white,
      fontFamily: defaultFontFamily,
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: TextStyle(
      color: AppColors.white,
      fontSize: 16.sp,
      fontFamily: defaultFontFamily,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      color: Colors.white.withValues(alpha: 0.8),
      fontFamily: defaultFontFamily,
      fontSize: 13.sp,
      fontWeight: FontWeight.w400,
    ),
    titleMedium: TextStyle(
      color: AppColors.white,
      fontSize: 16.sp,
      fontFamily: defaultFontFamilyMedium,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      color: AppColors.white,
      fontSize: 14.sp,
      fontFamily: defaultFontFamilyMedium,
      fontWeight: FontWeight.w500,
    ),
    displayLarge: TextStyle(
      fontSize: 16.sp,
      height: 1.5,
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
    displayMedium: TextStyle(fontSize: 16.sp, height: 1.5, color: Colors.white),
    labelLarge: TextStyle(fontSize: 14.sp, color: const Color(0xff6f85d5), height: 1),
    headlineLarge: TextStyle(
      color: AppColors.white,
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      fontFamily: defaultFontFamilyMedium,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all<double>(0.0),
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.kPrimaryColor.withValues(alpha: 0.6);
        }
        return AppColors.kPrimaryColor.withValues(alpha: 0.5);
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        return (states.contains(WidgetState.disabled)) ? Colors.white30 : Colors.lightBlue[100];
      }),
      textStyle: WidgetStateProperty.all<TextStyle>(
        const TextStyle(
          fontFamily: defaultFontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          height: 1,
        ),
      ),
      overlayColor: WidgetStateProperty.all<Color>(Colors.white10),
    ),
  ),
  splashColor: Colors.black.withValues(alpha: 0.1),
  highlightColor: const Color(0xff3C387B).withValues(alpha: 0.5),
  bottomSheetTheme: BottomSheetThemeData(
    dragHandleColor: AppColors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
    backgroundColor: AppColors.cardDarkBackgroundColor,
  ),
  dialogTheme: DialogThemeData(
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    backgroundColor: AppColors.cardDarkBackgroundColor,
  ),
  cardColor: AppColors.cardDarkBackgroundColor,
  scrollbarTheme: ScrollbarThemeData(
    radius: const Radius.circular(5),
    thumbColor: WidgetStateProperty.all(const Color(0xff3C387B).withValues(alpha: 0.5)),
  ),
  colorScheme: ColorScheme.fromSwatch().copyWith(
    onSurfaceVariant: Colors.white,
    secondary: Colors.white,
    brightness: Brightness.dark,
    outline: const Color(0xff6f85d5),
  ),
  extensions: <ThemeExtension<dynamic>>[
    CustomColors(
      primaryColor: AppColors.kPrimaryColor,
      formColor: AppColors.cardDarkBackgroundColor,
      iconPrimaryColor: AppColors.kPrimaryColor,
      backgroundTextField: AppColors.cardDarkBackgroundColor,
      smoothTextColor: const Color(0xFFFFFFFF),
      whiteAndBlack: AppColors.black,
      blackAndWhite: AppColors.white,
      dividerColor: Colors.grey.withAlpha(150),
      authButtonColor: const Color(0xff132137),
      selectedRowColor: const Color(0xff33477F),
      backgroundColorCircle: const Color(0xff383152),
      bottomSheetColor: AppColors.darkModeBackground,
    ),
  ],
);

SystemUiOverlayStyle darkSystemUiOverlayStyle = SystemUiOverlayStyle(
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: AppColors.darkModeBackground,
);

SystemUiOverlayStyle lightSystemUiOverlayStyle = SystemUiOverlayStyle(
  statusBarBrightness: Brightness.light,
  statusBarIconBrightness: Brightness.dark,
  systemNavigationBarIconBrightness: Brightness.dark,
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: AppColors.background,
);

SystemUiOverlayStyle homeLightSystemUiOverlayStyle = const SystemUiOverlayStyle(
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: Colors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
);

SystemUiOverlayStyle homeDarkSystemUiOverlayStyle = SystemUiOverlayStyle(
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
  statusBarColor: AppColors.darkModeBackground,
  systemNavigationBarColor: AppColors.darkModeBackground,
  systemNavigationBarIconBrightness: Brightness.light,
);

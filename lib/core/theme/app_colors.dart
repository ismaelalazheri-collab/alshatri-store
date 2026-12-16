import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'color_hex.dart';

class AppColors {
  AppColors._();

  static Color kPrimaryColor = HexColor("#01417E");
  static Color kPrimaryColor600 = HexColor("#012A54");
  static Color kPrimaryColor500 = HexColor("#013465");
  static Color kPrimaryColor400 = HexColor("#3387D7");
  static Color kPrimaryColor300 = HexColor("#66A5E1");
  static Color kPrimaryColor200 = HexColor("#99C3EB");
  static Color secondPrimaryColor = HexColor("#3387D7");
  static Color kPrimaryColor50 = HexColor("#E6F0FA");
  static Color secondColor = Colors.lightGreen;
  static Color secondColor50 = const Color.fromARGB(255, 158, 214, 95);
  static Color thirdColor = HexColor("#FFA43D");
  static Color emptyCardColor = AppColors.grey.withValues(alpha: 0.07);
  static const Color white = Color(0xFFFFFFFF);
  static Color background = const Color(0xFFF2F3F8);

  static Color darkModeBackground = HexColor('#0D0F15');
  static Color cardDarkBackgroundColor = HexColor('#131822');

  static const Color systemNavigationBarColor = Color(0xff161A3A);
  static Color backgroundCards = CupertinoColors.tertiarySystemFill.color.withValues(alpha: 0.05);
  static Color black = const Color(0xFF171717);
  static Color iconColor = Colors.grey[700]!;
  static Color errorColor = HexColor('#ff7a7a');
  static Color errorDeepColor = HexColor('#ed4954');
  static Color successColor = HexColor('#3bc99a');
  static const Color grey = Color(0xFF3A5160);
  static const Color greyShadow = Colors.grey;
  static Color cardShadow = greyShadow.withValues(alpha: 0.2);
  static Color get gray800 => const Color(0XFF4B4B4B);

  static const List<MaterialColor> primaries = <MaterialColor>[
    Colors.green,
    Colors.orange,
    Colors.blue,
    Colors.lightGreen,
    Colors.lightBlue,
    Colors.cyan,
    Colors.amber,
    Colors.lime,
    Colors.yellow,
    Colors.deepPurple,
    Colors.indigo,
    Colors.teal,
    Colors.deepOrange,
    Colors.brown,
    Colors.blueGrey,
  ];
}

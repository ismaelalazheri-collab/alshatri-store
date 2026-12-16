import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';

/// يطابق إعدادات [ReadMoreText] في المنشورات (`_PostDescription`).
class ServiceDescriptionReadMore extends StatelessWidget {
  const ServiceDescriptionReadMore({super.key, required this.text});

  final String text;

  static const _trimMode = TrimMode.Line;
  static const _trimLines = 3;
  static const _trimLength = 240;

  @override
  Widget build(BuildContext context) {
    return ReadMoreText(
      text,
      trimMode: _trimMode,
      trimLines: _trimLines,
      trimLength: _trimLength,
      style: context.textTheme.titleLarge,
      colorClickableText: context.themeData.primaryColor,
      trimCollapsedText: 'عرض المزيد',
      trimExpandedText: ' عرض اقل',
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' show PreviewData;
import 'package:flutter_link_previewer/flutter_link_previewer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/theme/app_colors.dart';

class LinkPreviewWidget extends StatefulWidget {
  final String message;
  final Function(String) onLinkPressed;

  const LinkPreviewWidget({
    super.key,
    required this.message,
    required this.onLinkPressed,
  });
  @override
  State<LinkPreviewWidget> createState() => _LinkPreviewWidgetState();
}

class _LinkPreviewWidgetState extends State<LinkPreviewWidget> {
  Map<String, PreviewData> datas = {};

  @override
  Widget build(BuildContext context) {
    return LinkPreview(
      imageWidth: double.infinity,
      width: MediaQuery.of(context).size.width * 0.7,
      padding: EdgeInsets.only(bottom: 16.h, left: 10.w, right: 10.w, top: 8.h),
      onLinkPressed: widget.onLinkPressed,
      enableAnimation: true,
      textStyle: context.textTheme.bodyMedium?.copyWith(
        color: AppColors.white,
      ),
      openOnPreviewImageTap: true,
      openOnPreviewTitleTap: true,
      onPreviewDataFetched: (previewData) {
        setState(() {
          datas = {
            ...datas,
            widget.message: previewData,
          };
        });
      },
      metadataTitleStyle: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 16.sp,
      ),
      metadataTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 13.sp,
      ),
      previewData: datas[widget.message],
      text: widget.message,
      linkStyle: const TextStyle(
        decoration: TextDecoration.none,
      ),
    );
  }
}

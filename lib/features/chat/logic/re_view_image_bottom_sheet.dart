import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ReViewImageBottomSheet {
  static void show({
    required BuildContext filterContext,
    required File image,
    required Future<void> Function() onSendMessage,
  }) {
    WoltModalSheet.show<void>(
      context: filterContext,
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            isTopBarLayerAlwaysVisible: true,
            leadingNavBarWidget: TextButton(
              style: TextButton.styleFrom(overlayColor: Colors.transparent),
              onPressed: () async {
                if (filterContext.mounted) {
                  Navigator.of(modalSheetContext).pop();
                }
                await onSendMessage.call();
              },
              child: Text(
                'إرسال',
                style: filterContext.textTheme.titleSmall?.copyWith(
                  color: filterContext.themeData.primaryColor,
                ),
              ),
            ),
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: Navigator.of(modalSheetContext).pop,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: AspectRatio(
                aspectRatio: 16 / 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(defaultBorderRadius.r),
                  child: Image.file(
                    image,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ];
      },
    );
  }
}

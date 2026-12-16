import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class TermsPrivacyPolicyBottomSheet {
  static void show({
    required BuildContext filterContext,
    required String topBarTitle,
    required Widget child,
  }) {
    WoltModalSheet.show<void>(
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      context: filterContext,
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            topBarTitle: Text(
              topBarTitle,
              style: modalSheetContext.textTheme.titleLarge?.copyWith(
                fontSize: 25.sp,
                color: modalSheetContext.themeData.primaryColor,
              ),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(
                alpha: 0.6,
              ),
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
              child: child,
            ),
          ),
        ];
      },
    );
  }
}

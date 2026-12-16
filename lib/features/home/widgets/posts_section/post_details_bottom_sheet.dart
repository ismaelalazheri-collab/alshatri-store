import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:building_materials/features/posts/views/widgets/post_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class PostDetailsBottomSheet {
  static void show(BuildContext filterContext, PostsCubit postsCubit, PostModel post) {
    WoltModalSheet.show<void>(
      context: filterContext,
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            topBarTitle: Text(
              'تفاصيل العروض',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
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
              child: BlocProvider.value(
                value: postsCubit,
                child: PostItem(post: post, showDividerAfterLastPost: false),
              ),
            ),
          ),
        ];
      },
    );
  }
}

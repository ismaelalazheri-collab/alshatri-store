import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/debouncer.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/core/widgets/base_app_bar_clipper.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';
import 'package:building_materials/features/chat/cubit/chat_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/animations/scale_animation.dart';

class ChatsViewAppBar extends StatelessWidget {
  const ChatsViewAppBar({super.key});

  static final Debouncer _debouncer = Debouncer(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    return BaseAppBarClipper(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
          child: Column(
            children: [
              Row(
                children: [
                  _buildActionButton(context: context, icon: AppIcons.shapeList, onPressed: () {}),
                  SizedBox(width: 10.w),

                  Expanded(child: _buildSearchAndActionsRow(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndActionsRow(BuildContext context) {
    return SizedBox(
      height: 50.h,
      child: Row(
        children: [
          Expanded(
            child: CustomTextFormField(
              controller: context.read<ChatCubit>().searchController,
              borderRadius: BorderRadius.circular(defaultBorderRadius.r),
              textInputAction: TextInputAction.done,
              prefixIcon: Icon(
                AppIcons.search,
                color: context.textTheme.bodySmall?.color,
                size: defaultIconSize + 5.w,
              ),
              hintText: 'البحث بالإسم',
              fillColor: context.customColors?.backgroundTextField,
              maxLength: 20,
              onChanged: (String value) {
                _debouncer.run(() {
                  context.read<ChatCubit>().setState();
                });
              },
              padding: EdgeInsets.symmetric(horizontal: 15.w),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ScaleAnimation(
      child: ConstrainedBox(
        constraints: BoxConstraints.tight(Size(45.w, 48.w)),
        child: const AspectRatio(
          aspectRatio: 1.9 / 2,
          child: CustomBackIconButton(padding: EdgeInsets.zero, color: AppColors.white),
          // RawMaterialButton(
          //   onPressed: onPressed,
          //   elevation: 0,
          //   visualDensity: const VisualDensity(vertical: -4, horizontal: -4),
          //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          //   fillColor: context.customColors?.backgroundTextField,
          //   child: SvgPicture.asset(
          //     ImagesConstants.flitter,
          //     colorFilter: ColorFilter.mode(context.textTheme.bodySmall!.color!, BlendMode.srcIn),
          //   ),
          // ),
        ),
      ),
    );
  }
}

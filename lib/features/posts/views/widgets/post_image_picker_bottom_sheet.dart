import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';

import '../../../../core/widgets/retrieve_images_widget.dart';

class PostImagePickerBottomSheet extends StatelessWidget {
  final SelectImageCubit selectImageCubit;
  final BuildContext baseContext;

  const PostImagePickerBottomSheet({
    super.key,
    required this.selectImageCubit,
    required this.baseContext,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.themeData.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return BlocBuilder<SelectImageCubit, SelectImageState>(
      builder: (context, state) {
        return Offstage(
          offstage: selectImageCubit.file != null,
          child: Padding(
            padding: EdgeInsets.only(
              right: defaultPadding.w,
              left: defaultPadding.w,
              top: 10.h,
              bottom: _getPaddingBottomSheet(context),
            ),
            child: SizedBox(
              height: 80.w,
              width: context.width,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildIconButton(
                    AppIcons.cameraAddFill,
                    onPressed: () => selectImageCubit.pickImagesFromCamera(context),
                  ),
                  SizedBox(width: 15.w),
                  _buildIconButton(
                    AppIcons.galleryAddFill,
                    onPressed: () => selectImageCubit.pickImagesFromGallery(context),
                  ),
                  SizedBox(width: 15.w),
                  const RetrieveImagesWidget(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIconButton(IconData icon, {VoidCallback? onPressed}) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultBorderRadius.r),
      ),
      height: 70.w,
      width: 70.w,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 0.6,
              color: baseContext.customColors!.blackAndWhite!.withValues(alpha: 0.1),
            ),
            borderRadius: BorderRadius.circular(defaultBorderRadius.r),
          ),
        ),
        icon: Icon(icon, size: 35.w),
      ),
    );
  }

  double _getPaddingBottomSheet(BuildContext context) =>
      context.viewInsetsOf.bottom * 0.04 + context.padding.bottom;
}

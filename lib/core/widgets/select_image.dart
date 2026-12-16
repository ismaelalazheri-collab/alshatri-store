import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/assets_constants.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';
import '../utils/image/select_image_cubit/select_image_cubit.dart';
import 'box_decoration.dart';
import 'cache_image.dart';
import 'custom_shader_mask.dart';

class SelectImage extends StatelessWidget {
  const SelectImage({super.key, this.image, this.titleImage, this.enableTitleImage = true});
  final String? image;
  final String? titleImage;
  final bool enableTitleImage;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectImageCubit, SelectImageState>(
      buildWhen: (previous, current) => current is OnPickImage,
      builder: (context, state) {
        final selectImageCubit = SelectImageCubit.get(context);
        File? fileImage = selectImageCubit.file;
        final isSelectedFileImage = fileImage != null;
        
        // Determine which image to display
        Widget imageWidget;
        if (isSelectedFileImage) {
          // User selected a new image, show the new one
          imageWidget = Image.file(fileImage, fit: BoxFit.cover);
        } else if (image != null && image!.isNotEmpty) {
          // No new image selected, show the existing one
          if (image!.startsWith('https')) {
            imageWidget = CacheImageWidget(url: image!, fit: BoxFit.cover, loadingBorderAll: 15.r);
          } else {
            imageWidget = Image.file(File(image!), fit: BoxFit.cover);
          }
        } else {
          // No image at all, show the placeholder
          imageWidget = _buildAddImageContainer(context);
        }
        
        return InkWell(
          onTap: () => selectImageCubit.pickImagesFromGallery(context),
          borderRadius: BorderRadius.circular(15.r),
          child: DottedBorder(
            borderType: BorderType.RRect,
            strokeWidth: 1.5,
            dashPattern: const [5],
            radius: Radius.circular(15.r),
            padding: EdgeInsets.zero,
            color: context.isDark
                ? context.customColors!.blackAndWhite!.withValues(alpha: 0.7)
                : AppColors.grey.withValues(alpha: 0.5),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: imageWidget,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddImageContainer(BuildContext context) {
    return Container(
      height: 200.h,
      width: context.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.w),
        color: context.customColors?.formColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomShaderMask(
            iconGradient: AppLinearGradient.iconGradient,
            child: SvgPicture.asset(ImagesConstants.galleryAdd, height: 50.h, width: 50.h),
          ),
          if (enableTitleImage)
            Padding(
              padding: EdgeInsets.only(top: 24.h),
              child: Text(
                titleImage ?? 'ارفق صورة الأداة',
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0XFF95979A),
                  fontSize: 16.sp,
                  fontFamily: defaultFontFamilyMedium,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

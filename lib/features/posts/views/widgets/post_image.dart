import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/core/widgets/cache_image.dart';

class PostImage extends StatelessWidget {
  const PostImage({super.key, required this.selectImageCubit});

  final SelectImageCubit selectImageCubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectImageCubit, SelectImageState>(
      builder: (context, state) {
        if (selectImageCubit.file?.path.isEmptyOrNull == false) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: SizedBox(
                width: context.width,
                height: context.height / 2.5,
                child: AspectRatio(
                  aspectRatio: 16 / 15,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: selectImageCubit.file!.path.isNetworkImages()
                              ? CacheImageWidget(
                                  url: selectImageCubit.file!.path,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(selectImageCubit.file!.path),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      Positioned(
                        right: 10.w,
                        top: 10.h,
                        child: IconButton(
                          onPressed: () => selectImageCubit
                            ..clearImage()
                            ..setState(),
                          padding: EdgeInsets.zero,
                          visualDensity: const VisualDensity(
                            horizontal: -2,
                            vertical: -2,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.black,
                          ),
                          icon: Icon(
                            Icons.close,
                            size: defaultIconSize.w,
                            color: AppColors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}

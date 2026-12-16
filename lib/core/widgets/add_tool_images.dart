import 'dart:io' show File;

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_icons.dart';
import '../constants/assets_constants.dart';
import '../theme/app_colors.dart';
import '../theme/theme.dart';
import '../utils/image/select_image_cubit/select_image_cubit.dart';
import 'cache_image.dart';

class AddToolImages extends StatefulWidget {
  const AddToolImages({super.key, this.listImages, required this.maxWidth});
  final List<XFile>? listImages;
  final double maxWidth;
  @override
  State<AddToolImages> createState() => _AddToolImagesState();
}

class _AddToolImagesState extends State<AddToolImages> with SingleTickerProviderStateMixin {
  late SelectImageCubit _selectImageCubit;
  late Animation<double> _animationBorder;
  late Animation<double> _animationImageSize;
  late Animation<double> _animationImageWidth;
  late Animation<double> _animationPadding;
  late Animation<double> _animationReviewImage;

  @override
  void initState() {
    super.initState();
    _selectImageCubit = BlocProvider.of<SelectImageCubit>(context);
    _selectImageCubit.addImageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    if (widget.listImages?.isEmptyOrNull == false) {
      _selectImageCubit.clearSelectedImages();
      _selectImageCubit.selectedImagesMethod(widget.listImages!);
    }
  }

  @override
  void didChangeDependencies() {
    _animationBorder = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _animationImageSize = Tween<double>(begin: 0.0, end: 180).animate(curve);

    _animationPadding = Tween<double>(begin: 0.0, end: 28).animate(curve);
    _animationImageWidth = Tween<double>(begin: 0.0, end: 180).animate(curve);
    _animationReviewImage = Tween<double>(begin: 0.0, end: 50).animate(curve);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _selectImageCubit.addImageAnimationController.dispose();
    super.dispose();
  }

  late final curve = CurvedAnimation(
    parent: _selectImageCubit.addImageAnimationController,
    curve: Curves.fastOutSlowIn,
  );
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectImageCubit, SelectImageState>(
      bloc: _selectImageCubit,
      builder: (context, state) {
        bool isSelected = _selectImageCubit.selectedImages.isNotEmpty;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildImageSelectionRow(_selectImageCubit, isSelected, state),
            SizedBox(height: defaultPadding.w),
            _buildReviewImages(_selectImageCubit, isSelected),
          ],
        );
      },
    );
  }

  Widget _buildImageSelectionRow(SelectImageCubit cubit, bool isSelected, SelectImageState state) {
    return AnimatedBuilder(
      animation: _animationBorder,
      builder: (context, child) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildImageSelected(isSelected, cubit, state),
            SizedBox(width: _animationPadding.value.w),
            Flexible(child: _buildAddImageButton(cubit, isSelected)),
          ],
        );
      },
    );
  }

  Widget _buildAddImageButton(SelectImageCubit cubit, bool isSelected) {
    double radius = 18.w;
    return GestureDetector(
      onTap: () => cubit.pickMultiImageGallery(),
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(top: 24.h),
          child: DottedBorder(
            color: AppColors.gray800.withValues(alpha: 0.5),
            strokeWidth: 1.w,
            radius: Radius.circular(radius),
            borderType: BorderType.RRect,
            dashPattern: const [7],
            child: Container(
              height: 180.w,
              width: context.width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                color: context.customColors?.formColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: SvgPicture.asset(
                      ImagesConstants.galleryAdd,
                      height: 50.h,
                      width: 50.h,
                      color: AppColors.kPrimaryColor,
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: Text(
                      isSelected ? 'إضافة صورة اخرى' : 'ارفق صور الأداة',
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
            ),
          ),
        ),
      ),
    );
  }

  AnimatedBuilder _buildReviewImages(SelectImageCubit cubit, bool isSelected) {
    return AnimatedBuilder(
      animation: _animationBorder,
      builder: (context, child) {
        return _reviewImages(cubit, context);
      },
    );
  }

  Widget _buildImageSelected(bool isSelected, SelectImageCubit cubit, SelectImageState state) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(top: 24.h),
        child: DottedBorder(
          color: AppColors.gray800
              .withValues(alpha: _animationBorder.value)
              .withValues(alpha: _animationBorder.value > 0 ? 0.5 : 0),
          strokeWidth: 1.w,
          radius: Radius.circular(18.r),
          borderType: BorderType.RRect,
          dashPattern: const [7],
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: SizedBox(
              height: _animationImageSize.value.w,
              width: _animationImageWidth.value.w,
              child: (isSelected && cubit.selectedImages.isNotEmpty)
                  ? AspectRatio(
                      aspectRatio: 16 / 9,
                      child: !cubit.selectedImages[cubit.imageReviewIndex].path.isNetworkImages()
                          ? AdaptiveImage(path: cubit.selectedImages[cubit.imageReviewIndex].path)
                          : CacheImageWidget(
                              url: cubit.selectedImages[cubit.imageReviewIndex].path,
                              fit: BoxFit.cover,
                            ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _reviewImages(SelectImageCubit cubit, BuildContext context) {
    return SizedBox(
      width: context.width.w,
      height: _animationReviewImage.value.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(cubit.selectedImages.length, (index) {
          bool isSelectedImage = cubit.imageReviewIndex == index;

          return Flexible(
            child: GestureDetector(
              onTap: () => cubit.onSelectedReviewImage(index),
              child: Opacity(
                opacity: _animationBorder.value,
                child: Container(
                  alignment: Alignment.center,
                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                  clipBehavior: Clip.hardEdge,
                  height: 50.w,
                  width: 50.w,
                  decoration: BoxDecoration(
                    border: isSelectedImage
                        ? Border.all(
                            color: AppColors.kPrimaryColor.withValues(alpha: 0.5),
                            width: 1,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: !cubit.selectedImages[index].path.isNetworkImages()
                              ? AdaptiveImage(
                                  path: cubit.selectedImages[index].path,

                                  opacity: isSelectedImage
                                      ? const AlwaysStoppedAnimation(.8)
                                      : null,
                                  colorBlendMode: BlendMode.srcIn,
                                )
                              : CacheImageWidget(
                                  url: cubit.selectedImages[index].path,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        if (isSelectedImage)
                          Positioned(
                            child: InkWell(
                              onTap: () {
                                if (cubit.selectedImages[index].path.isNetworkImages()) {
                                  context.read<SelectImageCubit>().deletedImages.add(
                                    cubit.selectedImages[index].path,
                                  );
                                }
                                cubit.deleteImage(index);
                              },
                              child: Icon(AppIcons.delete, color: AppColors.white, size: 23.w),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class AdaptiveImage extends StatelessWidget {
  const AdaptiveImage({
    super.key,
    required this.path,
    this.opacity,
    this.colorBlendMode,
    this.height,
    this.width,
  });
  final String path;
  final BlendMode? colorBlendMode;
  final double? height;
  final double? width;
  final Animation<double>? opacity;
  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        opacity: opacity,
        height: height,
        width: width,
        colorBlendMode: colorBlendMode,
      );
    } else {
      return Image.file(
        File(path),

        height: height,
        width: width,
        fit: BoxFit.cover,
        opacity: opacity,
        colorBlendMode: colorBlendMode,
      );
    }
  }
}

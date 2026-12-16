import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/features/services/presentation/bloc/service_images_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceImagesPicker extends StatelessWidget {
  const ServiceImagesPicker({super.key, required this.cubit});
  final ServiceImagesCubit cubit;

  static const List<String> _labels = [
    'الرئيسية (إجبارية)',
    'صورة 2 (اختيارية)',
    'صورة 3 (اختيارية)',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServiceImagesCubit, ServiceImagesState>(
      bloc: cubit,
      builder: (context, state) {
        final count = cubit.filledSlotsCount;

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'صور الخدمة',
                  textAlign: TextAlign.end,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(width: 12.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: AppColors.kPrimaryColor200.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '$count/3',
                    style: context.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.kPrimaryColor600,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'الأولى إجبارية، الباقي اختياري',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final spacing = 12.w;
                final totalW = constraints.maxWidth;
                final slotW = ((totalW - spacing * 2) / 3).clamp(72.w, 118.w);
                final rowWidth = slotW * 3 + spacing * 2;

                return Center(
                  child: SizedBox(
                    width: rowWidth.clamp(0.0, totalW),
                    height: 130.h,
                    child: ReorderableListView(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      onReorder: cubit.reorder,
                      children: List.generate(3, (index) {
                        final file = state.localFiles[index];
                        final networkUrl = state.remoteUrls[index];
                        final gapBefore = index > 0 ? spacing : 0.0;
                        final filled = file != null || (networkUrl != null && networkUrl.isNotEmpty);
                        return Padding(
                          key: ValueKey<String>('service_image_slot_$index'),
                          padding: EdgeInsetsDirectional.only(start: gapBefore),
                          child: SizedBox(
                            width: slotW,
                            child: _ImageSlotTile(
                              index: index,
                              label: _labels[index],
                              slotWidth: slotW,
                              file: file,
                              networkUrl: networkUrl,
                              slotFilled: filled,
                              onPick: () => cubit.pickForIndexFromGallery(context, index),
                              onRemove: filled ? () => cubit.removeAt(index) : null,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _ImageSlotTile extends StatelessWidget {
  const _ImageSlotTile({
    required this.index,
    required this.label,
    required this.slotWidth,
    required this.file,
    required this.networkUrl,
    required this.slotFilled,
    required this.onPick,
    this.onRemove,
  });

  final int index;
  final String label;
  final double slotWidth;
  final File? file;
  final String? networkUrl;
  final bool slotFilled;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final radius = 12.r;
    final boxH = (slotWidth * 0.92).clamp(72.h, 102.h);
    final dotColor = slotFilled
        ? AppColors.kPrimaryColor400.withValues(alpha: 0.85)
        : AppColors.grey.withValues(alpha: 0.35);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onPick,
          child: DottedBorder(
            color: dotColor,
            strokeWidth: 1.2.w,
            radius: Radius.circular(radius),
            borderType: BorderType.RRect,
            dashPattern: const [5, 4],
            child: Container(
              width: slotWidth,
              height: boxH,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                color: AppColors.background,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: _buildPreview(context),
                    ),
                  ),
                  if (onRemove != null)
                    Positioned(
                      top: 4.h,
                      right: 4.w,
                      child: InkWell(
                        onTap: onRemove,
                        child: Container(
                          padding: EdgeInsets.all(5.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.55),
                          ),
                          child: Icon(Icons.close, size: 14.w, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.grey.withValues(alpha: slotFilled ? 1 : 0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(BuildContext context) {
    if (file != null) {
      return Image.file(file!, fit: BoxFit.cover);
    }
    final url = networkUrl;
    if (url != null && url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://'))) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, __) => Center(
          child: SizedBox(
            width: 22.w,
            height: 22.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.kPrimaryColor500,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => _placeholder(context),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          index == 0 ? Icons.add_a_photo_rounded : Icons.perm_media_outlined,
          size: (slotWidth * 0.28).clamp(22.w, 32.w),
          color: AppColors.kPrimaryColor500,
        ),
      ],
    );
  }
}

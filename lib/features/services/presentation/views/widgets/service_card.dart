import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/get_owner_and_contact.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/presentation/bloc/services_cubit.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_delete_confirm_dialog.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_description_read_more.dart';
import 'package:building_materials/features/services/presentation/views/widgets/service_work_type_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/widgets/cache_image.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServicesCubit>();
    final isOwner = cubit.isOwnerOf(service);
    final description = service.description.trim();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: defaultPadding.w, vertical: 8.h),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: context.themeData.cardColor,
          border: Border.all(color: AppColors.grey.withValues(alpha: 0.12), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ServiceCardImageHeader(service: service, isOwner: isOwner),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TitleAndTimeRow(service: service),
                  if (description.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    ServiceDescriptionReadMore(text: description),
                  ],
                  SizedBox(height: 12.h),
                  _PublisherAndContactRow(service: service),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCardImageHeader extends StatefulWidget {
  const _ServiceCardImageHeader({required this.service, required this.isOwner});
  final ServiceModel service;
  final bool isOwner;

  @override
  State<_ServiceCardImageHeader> createState() => _ServiceCardImageHeaderState();
}

class _ServiceCardImageHeaderState extends State<_ServiceCardImageHeader> {
  int _currentIndex = 0;

  List<String> get _imageUrls => widget.service.images.where((e) => e.trim().isNotEmpty).toList();

  @override
  void didUpdateWidget(covariant _ServiceCardImageHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUrls = oldWidget.service.images.where((e) => e.trim().isNotEmpty).length;
    final newUrls = _imageUrls.length;
    if (oldUrls != newUrls) {
      _currentIndex = 0;
    } else {
      final last = _imageUrls.length - 1;
      if (last >= 0 && _currentIndex > last) _currentIndex = last;
    }
  }

  @override
  Widget build(BuildContext context) {
    final urls = _imageUrls;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          alignment: Alignment.topCenter,
          children: [
            if (urls.isEmpty)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ColoredBox(color: AppColors.grey.withValues(alpha: 0.1)),
              )
            else
              CarouselSlider.builder(
                itemCount: urls.length,
                options: CarouselOptions(
                  aspectRatio: 16 / 9,
                  viewportFraction: 1,
                  padEnds: false,
                  enlargeCenterPage: false,
                  enableInfiniteScroll: urls.length > 1,
                  autoPlay: urls.length > 1,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 580),
                  autoPlayCurve: Curves.easeOutCubic,
                  onPageChanged: (index, reason) {
                    if (!mounted || index == _currentIndex) return;
                    setState(() => _currentIndex = index);
                  },
                ),
                itemBuilder: (_, index, _) {
                  return CacheImageWidget(
                    url: urls[index],
                    fit: BoxFit.cover,
                    width: context.width,
                  );
                },
              ),
            Positioned(
              top: 20.h,
              right: 20.w,
              left: 20.w,
              child: Row(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ServiceWorkTypeChip(workType: widget.service.workType),
                  if (widget.isOwner) ...[
                    SizedBox(width: 8.w),
                    _ServiceCardOptionsMenu(service: widget.service),
                  ],
                ],
              ),
            ),
            if (urls.length > 1)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 20.h,
                child: Center(
                  child: _ServiceCardImageDots(activeIndex: _currentIndex, count: urls.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCardImageDots extends StatelessWidget {
  const _ServiceCardImageDots({required this.activeIndex, required this.count});
  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedOpacity(
          opacity: active ? 1 : 0.72,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              height: active ? 8.h : 7.h,
              width: active ? 20.w : 7.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.r),
                color: active ? primary : Colors.black.withValues(alpha: 0.50),
                // Colors.white.withValues(alpha: 0.55),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ServiceCardOptionsMenu extends StatelessWidget {
  const _ServiceCardOptionsMenu({required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      splashRadius: 22.r,
      offset: Offset(0, 40.h),
      color: context.themeData.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      child: Container(
        width: 34.r,
        height: 34.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.38),
        ),
        child: Icon(AppIcons.moreVertical, size: 17.sp, color: Colors.white),
      ),
      onSelected: (value) {
        if (value == 'edit') {
          Navigator.of(
            context,
          ).pushNamed(AppRoutesConstants.addOrUpdateServiceView, arguments: service);
          return;
        }
        if (value == 'delete') {
          showServiceDeleteConfirmDialog(context: context, service: service);
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(AppIcons.edit, size: 20.sp, color: context.themeData.iconTheme.color),
              SizedBox(width: 10.w),
              Text('تعديل', style: context.textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(AppIcons.delete, size: 20.sp, color: AppColors.errorColor),
              SizedBox(width: 10.w),
              Text(
                'حذف',
                style: context.textTheme.bodyMedium?.copyWith(color: AppColors.errorColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TitleAndTimeRow extends StatelessWidget {
  const _TitleAndTimeRow({required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final relative = timeago.format(service.createdAt, locale: locale);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            service.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          relative,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.customColors?.blackAndWhite?.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

class _PublisherAndContactRow extends StatelessWidget {
  const _PublisherAndContactRow({required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: context.themeData.primaryColor.withValues(alpha: 0.08),
            backgroundImage: CachedNetworkImageProvider(service.userImage),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              service.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 8.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ContactIconButton(
                icon: AppIcons.call,
                tooltip: 'اتصال',
                onPressed: () => _call(service.phoneNumber),
              ),
              SizedBox(width: 4.w),
              _ContactIconButton(
                icon: AppIcons.messageSMS,
                tooltip: 'رسائل',
                onPressed: () => IsUserRegistered(
                  context: context,
                  onTap: () => ChattingWithOwnerProduct(
                    userId: service.userId,
                    context: context,
                  ).chattingWithOwner(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    await launchUrl(uri);
  }
}

class _ContactIconButton extends StatelessWidget {
  const _ContactIconButton({required this.icon, required this.onPressed, this.tooltip});

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = context.themeData.colorScheme;
    final primary = scheme.primary;
    final isDark = context.isDark;
    final background = isDark ? primary.withValues(alpha: 0.22) : primary.withValues(alpha: 0.10);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.14) : primary.withValues(alpha: 0.22);
    final iconColor = isDark ? Colors.white : primary;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      padding: EdgeInsets.all(6.r),
      constraints: BoxConstraints(minWidth: 40.w, minHeight: 40.w),
      style: IconButton.styleFrom(
        foregroundColor: iconColor,
        backgroundColor: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      icon: Icon(icon, size: 20.sp, color: iconColor),
    );
  }
}

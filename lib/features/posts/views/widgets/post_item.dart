import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:building_materials/features/posts/views/widgets/post_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:readmore/readmore.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/animations/custom_rect_tween.dart';
import '../../../../core/widgets/cache_image.dart';

class PostItem extends StatelessWidget {
  const PostItem({super.key, required this.post, this.showDividerAfterLastPost = true});
  final PostModel post;
  final bool showDividerAfterLastPost;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PostHeader(post: post),
        _PostDescription(post: post),
        SizedBox(height: 10.h),
        if (!showDividerAfterLastPost)
          Hero(
            tag: 'image_${post.id}',
            flightShuttleBuilder:
                (context, animation, flightDirection, fromHeroContext, toHeroContext) =>
                    toHeroContext.widget,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 230.h, maxWidth: context.width),
              child: OverflowBox(
                maxWidth: context.width * 5 / 8,
                minWidth: context.width * 5 / 8,
                child: CacheImageWidget(
                  loadingBorderAll: 24.r,
                  width: context.width,
                  widgetLoading: Image.asset(
                    ImagesConstants.placeholder,
                    height: 100.h,
                    width: 100.w,
                    fit: BoxFit.contain,
                  ),
                  url: post.imageUrl.validate(),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          )
        else
          _PostImage(post: post, maxHeight: 400.h),
        PostActions(post),
        if (showDividerAfterLastPost) _buildDivider(context),
      ],
    );
  }

  Widget _buildDivider(BuildContext context) {
    return ColoredBox(
      color: AppColors.grey.withValues(alpha: 0.2),
      child: SizedBox(height: 8.h, width: context.width),
    );
  }
}

class _PostHeader extends StatelessWidget {
  final PostModel post;

  const _PostHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2, horizontal: -2),
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
      leading: _buildUserImage(context),
      title: Row(
        children: [
          Expanded(child: Text(post.username, style: context.textTheme.titleMedium)),
          Text(
            timeago.format(post.timestamp, locale: Localizations.localeOf(context).languageCode),
            style: context.textTheme.bodySmall,
          ),
        ],
      ),
      subtitle: Text(
        post.category.name,
        style: context.textTheme.bodySmall?.copyWith(fontFamily: defaultFontFamilySemiBold),
      ),
    );
  }

  Hero _buildUserImage(BuildContext context) {
    double radius = 40.w;
    return Hero(
      tag: post.id.validate(),
      createRectTween: (begin, end) {
        return CustomRectTween(begin: begin!, end: end!);
      },
      child: post.userImage.isEmptyOrNull
          ? DecoratedBox(
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: SizedBox(
                height: radius,
                width: radius,
                child: FittedBox(
                  child: Image.asset(
                    ImagesConstants.profile,
                    height: radius,
                    width: radius,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )
          : CacheImageWidget(
              url: post.userImage,
              shapeCircle: true,
              isCircleShimmer: true,
              height: radius,
              width: radius,
              fit: BoxFit.cover,
            ),
    );
  }
}

class _PostDescription extends StatelessWidget {
  final PostModel post;

  const _PostDescription({required this.post});
  static const _trimMode = TrimMode.Line;
  static const _trimLines = 3;
  static const _trimLength = 240;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: ReadMoreText(
        post.description,
        trimMode: _trimMode,
        trimLines: _trimLines,
        trimLength: _trimLength,
        style: context.textTheme.titleLarge,
        colorClickableText: context.themeData.primaryColor,
        trimCollapsedText: 'عرض المزيد',
        trimExpandedText: ' عرض اقل',
      ),
    );
  }
}

class _PostImage extends StatelessWidget {
  final PostModel post;
  final double maxHeight;
  const _PostImage({required this.post, required this.maxHeight});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight, minWidth: context.width, minHeight: 200.h),
      child: CacheImageWidget(
        loadingBorderAll: defaultBorderRadius.r,
        url: post.imageUrl!,
        fit: BoxFit.cover,
      ),
    );
  }
}

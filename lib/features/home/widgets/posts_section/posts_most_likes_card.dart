import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/home/widgets/posts_section/post_owner_details.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class PostsMostLikesCard extends StatelessWidget {
  final PostModel post;

  const PostsMostLikesCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.bottomStart,
      children: [
        _buildPostImage(context),
        _buildGradient(),
        PostOwnerDetails(post: post),
        _buildLikeCount(context),
      ],
    );
  }

  Widget _buildPostImage(BuildContext context) {
    return Hero(
      tag: 'image_${post.id}',
      child: OverflowBox(
        maxWidth: context.width * 7 / 8,
        minWidth: context.width * 7 / 8,
        child: CacheImageWidget(
          loadingBorderAll: 24.r,
          width: context.width,
          widgetLoading: Image.asset(ImagesConstants.placeholder, fit: BoxFit.cover),
          url: post.imageUrl.validate(),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildLikeCount(BuildContext context) {
    return Positioned(
      top: defaultPadding.h,
      left: defaultPadding.w,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: ColoredBox(
          color: AppColors.kPrimaryColor,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
            child: Row(
              spacing: 10.w,
              children: [
                SvgPicture.asset(
                  ImagesConstants.likeFill,
                  height: defaultIconSize.w,
                  width: defaultIconSize.w,
                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                ),
                Text(
                  '${post.likes} إعجاب',
                  style: context.textTheme.titleSmall?.copyWith(color: AppColors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradient({Alignment? begin, Alignment? end}) {
    final isTopGradient = begin == Alignment.bottomCenter;
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: isTopGradient ? 0.5 : 0.7),
            ],
            begin: begin ?? Alignment.topCenter,
            end: end ?? Alignment.bottomCenter,
            stops: isTopGradient ? [0.7, 1.0] : const [0.7, 0.95],
          ),
        ),
      ),
    );
  }
}

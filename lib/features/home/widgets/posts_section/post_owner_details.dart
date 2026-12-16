import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class PostOwnerDetails extends StatelessWidget {
  const PostOwnerDetails({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (post.userImage.isEmptyOrNull)
                  SizedBox(
                    height: 40.w,
                    width: 40.w,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(ImagesConstants.profile),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  )
                else
                  CacheImageWidget(
                    url: post.userImage,
                    shapeCircle: true,
                    isCircleShimmer: true,
                    height: 40.w,
                    width: 40.w,
                    fit: BoxFit.cover,
                  ),
                SizedBox(width: 10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.username,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: context.textTheme.titleMedium?.copyWith(color: AppColors.white),
                    ),
                    Row(
                      spacing: 5.w,
                      children: [
                        Text(
                          timeago.format(
                            post.timestamp,
                            locale: Localizations.localeOf(context).languageCode,
                          ),
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.white70),
                        ),
                        Icon(AppIcons.timer, size: defaultIconSize.w - 10, color: Colors.white70),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

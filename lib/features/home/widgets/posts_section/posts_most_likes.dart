import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/core/widgets/shimmer.dart';
import 'package:building_materials/features/home/widgets/posts_section/post_details_bottom_sheet.dart';
import 'package:building_materials/features/home/widgets/posts_section/posts_most_likes_card.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../posts/views/widgets/posts_card_empty.dart';

class PostsMostLikes extends StatelessWidget {
  const PostsMostLikes({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: context.read<PostsCubit>().getPostsWithLimit(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingPosts(context);
        } else if (snapshot.hasError) {
          return Center(child: NotFoundData(error: snapshot.error.toString()));
        } else if (snapshot.data.isEmptyOrNull) {
          return const PostsCardEmpty();
        } else {
          final posts = List<PostModel>.from(snapshot.data!)
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return _buildCarouselPosts(context, posts);
        }
      },
    );
  }

  Widget _buildCarouselPosts(BuildContext context, List<PostModel> posts) {
    return Padding(
      padding: EdgeInsets.only(left: 20.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 230.h, maxWidth: context.width),
        child: CarouselView.weighted(
          itemSnapping: true,
          reverse: false,
          onTap: (value) {
            PostDetailsBottomSheet.show(context, context.read<PostsCubit>(), posts[value]);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
            side: BorderSide(color: AppColors.grey.withValues(alpha: 0.1)),
          ),
          flexWeights: const <int>[10, 1],
          children: posts.map((post) => PostsMostLikesCard(post: post)).toList(),
        ),
      ),
    );
  }

  Widget _buildLoadingPosts(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 230.h, maxWidth: context.width),
        child: CarouselView.weighted(
          itemSnapping: true,
          reverse: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
            side: BorderSide(color: AppColors.grey.withValues(alpha: 0.1)),
          ),
          flexWeights: const <int>[10, 1],
          children: List.generate(
            5,
            (index) => ClipRect(
              child: OverflowBox(
                maxWidth: context.width * 7 / 8,
                minWidth: context.width * 7 / 8,
                child: const CustomShimmer(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

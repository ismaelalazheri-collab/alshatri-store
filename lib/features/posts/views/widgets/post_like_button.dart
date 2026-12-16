import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/data/post_model.dart';

class PostLikeButton extends StatefulWidget {
  final PostModel post;

  const PostLikeButton({required this.post, super.key});

  @override
  State<PostLikeButton> createState() => _PostLikeButtonState();
}

class _PostLikeButtonState extends State<PostLikeButton> {
  late ValueNotifier<int> intermentLikes;

  @override
  void initState() {
    super.initState();
    intermentLikes = ValueNotifier(widget.post.likes);
  }

  @override
  void dispose() {
    intermentLikes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: intermentLikes,
      builder: (context, valueLikes, child) {
        final currentUserId = getIt.get<FirebaseAuth>().currentUser?.uid;
        final isLiked = widget.post.likedBy.contains(currentUserId);
        return _buildActionButton(
          color: isLiked ? AppColors.kPrimaryColor : null,
          context: context,
          text: '${widget.post.likedBy.length} معجبًا',
          icon: isLiked ? ImagesConstants.likeFill : ImagesConstants.like,
          onTap: () {
            IsUserRegistered(
              context: context,
              onTap: () {
                _toggleLike(widget.post, currentUserId, isLiked);
                context.read<PostsCubit>().likeOrUnLikePost(widget.post.id!);
              },
            );
          },
        );
      },
    );
  }

  void _toggleLike(PostModel post, String? currentUserId, bool isLiked) {
    if (isLiked) {
      post.likedBy.remove(currentUserId);
      intermentLikes.value--;
    } else {
      post.likedBy.add(currentUserId!);
      intermentLikes.value++;
    }
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String text,
    String? icon,
    VoidCallback? onTap,
    IconData? iconData,
    Color? color,
  }) {
    Color baseColor = color ?? (context.isDark ? Colors.grey.shade600 : Colors.grey.shade500);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30.r),
      child: ScaleAnimation(
        child: Row(
          spacing: 10.w,
          children: [
            if (iconData != null)
              Icon(
                iconData,
                size: defaultIconSize.w,
                color: baseColor,
              )
            else
              SvgPicture.asset(
                icon ?? ImagesConstants.like,
                height: defaultIconSize.w,
                width: defaultIconSize.w,
                colorFilter: ColorFilter.mode(
                  baseColor,
                  BlendMode.srcIn,
                ),
              ),
            Text(text),
          ],
        ),
      ),
    );
  }
}

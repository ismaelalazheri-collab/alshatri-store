import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/networking/network_info.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/services/deep_link/share_post_service.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/animations/animation_dialog.dart';
import 'package:building_materials/core/widgets/animations/custom_rect_tween.dart';
import 'package:building_materials/core/widgets/animations/hero_dialog_route.dart';
import 'package:building_materials/core/widgets/animations/scale_animation.dart';
import 'package:building_materials/core/widgets/custom_focused_menu.dart';
import 'package:building_materials/core/widgets/focused_menu_delate_and_edit_items.dart';
import 'package:building_materials/core/widgets/owner_details.dart';
import 'package:building_materials/features/posts/cubit/posts_cubit.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:building_materials/features/posts/views/widgets/post_like_button.dart';
import 'package:building_materials/features/posts/views/widgets/post_owner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/helpers/get_owner_and_contact.dart';
import '../../../../core/helpers/helper_user.dart';
import '../../../../core/networking/firebase_collections.dart';
import '../../../../core/utils/is_user_registered.dart';
import '../../../../core/widgets/custom_toast.dart';
import '../../../auth/data/models/user_model.dart';

class PostActions extends StatelessWidget {
  final PostModel post;
  const PostActions(this.post, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PostLikeButton(post: post),
          _buildContactButton(context, post.userId),
          _buildShareButton(context),
          _buildDetailsButton(context),
        ],
      ),
    );
  }

  Widget _buildShareButton(BuildContext context) {
    return _buildActionButton(
      context: context,
      text: 'مشاركة',
      iconData: AppIcons.share,
      onTap: () async {
        final postId = post.id;
        if (postId == null || postId.isEmpty) {
          CustomToast.showErrorToast('تعذّر مشاركة هذا المنشور');
          return;
        }
        await const SharePostService().sharePost(
          context: context,
          postId: postId,
          description: post.description,
        );
      },
    );
  }

  Widget _buildContactButton(BuildContext context, String ownerId) {
    return _buildActionButton(
      context: context,
      text: 'تواصل',
      icon: ImagesConstants.chatRound,
      onTap: () => IsUserRegistered(
        context: context,
        onTap: () => ChattingWithOwnerProduct(
          productDetailsModel: null,
          userId: ownerId,
          context: context,
        ).chattingWithOwner(),
      ),
    );
  }

  Widget _buildDetailsButton(BuildContext context) {
    bool isAdmin = _isAdmin();

    return Builder(
      builder: (context) {
        return _buildActionButton(
          context: context,
          text: 'تفاصيل',
          iconData: Icons.more_horiz,
          onTap: () {
            isAdmin ? _updateOrDeletePostDialog(context, post) : _showOwnerDetails(context);
          },
        );
      },
    );
  }

  bool _isAdmin() {
    bool isMyPost =
        getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager &&
        getIt.get<FirebaseAuth>().currentUser?.uid == post.userId;
    return isMyPost;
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
              Icon(iconData, size: defaultIconSize.w, color: baseColor)
            else
              SvgPicture.asset(
                icon ?? ImagesConstants.like,
                height: defaultIconSize.w,
                width: defaultIconSize.w,
                colorFilter: ColorFilter.mode(baseColor, BlendMode.srcIn),
              ),
            Text(text),
          ],
        ),
      ),
    );
  }

  void _updateOrDeletePostDialog(BuildContext context, PostModel post) {
    context.showDialogMassage(
      child: CustomFocusedMenuHolder(
        menuItems: FocusedMenuDelateAndEditItem(
          onDelete: () => context.awesomeDialog(
            context: context,
            dialogType: CustomDialogType.question,
            color: AppColors.errorDeepColor,
            btnOkText: 'حذف',
            title: 'حذف العروض',
            description: 'لن تتمكن من استعادة العروض بعد الحذف، هل تريد الحذف؟',
            btnOkOnPress: () {
              context.read<PostsCubit>().deletePost(post.id!);
            },
          ),
          onEdit: () =>
              Navigator.pushNamed(context, AppRoutesConstants.addOrUpdatePostView, arguments: post),
        ).focusedMenuItems(context),
      ),
    );
  }

  void _showOwnerDetails(BuildContext context) {
    Navigator.of(context).push(
      HeroDialogRoute(
        builder: (context) {
          return Center(
            child: Hero(
              tag: post.id.validate(),
              createRectTween: (begin, end) {
                return CustomRectTween(begin: begin!, end: end!);
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Material(
                  borderRadius: BorderRadius.circular(30.r),
                  color: context.themeData.cardColor,
                  child: FutureBuilder<OwnerModel>(
                    future: _fetchOwnerDetails(post.userId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const LoadingAdminDetails();
                      } else if (snapshot.hasError) {
                        return SizedBox(
                          height: 100.h,
                          child: Center(child: Text(snapshot.error.toString())),
                        );
                      } else if (snapshot.hasData) {
                        return PostOwner(owner: snapshot.data!);
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<OwnerModel> _fetchOwnerDetails(String userId) async {
    try {
      final fireStore = getIt.get<FirebaseFirestore>();

      final getOwner = await fireStore.collection(FirebaseCollections.users).doc(userId).get();
      if (!getOwner.exists) {
        CustomToast.showErrorToast('owner not found');
      }
      return OwnerModel.fromMap(getOwner.data()!, getOwner.id);
    } catch (_) {
      if (await getIt.get<NetworkInfo>().isConnected == false) {
        throw ErrorMessages.noInternetError;
      }
      rethrow;
    }
  }
}

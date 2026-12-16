import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:building_materials/features/chat/data/model/messages_view_parameters.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/is_user_registered.dart';

class UsersListView extends StatelessWidget {
  final UserModel user;

  const UsersListView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _buildImage(user),
      title: Text(user.name, style: context.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        maxLines: 1,
        user.isOnline == "true" ? 'متصل' : 'غير متصل',
        style: context.textTheme.bodySmall,
      ),
      isThreeLine: false,
      titleAlignment: ListTileTitleAlignment.center,
      enableFeedback: true,
      dense: true,
      titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.sp, height: 1.2.h),
      subtitleTextStyle: TextStyle(height: 2.h),
      horizontalTitleGap: 15.w,
      onTap: () =>
          IsUserRegistered(context: context, onTap: () => _goToMessagesView(user, context)),
    );
  }

  Widget _buildImage(UserModel user) {
    return !user.profileImage.isEmptyOrNull
        ? Hero(
            tag: user.profileImage.validate(),
            child: CacheImageWidget(
              url: user.profileImage.validate(),
              isCircleShimmer: true,
              shapeCircle: true,
              fit: BoxFit.cover,
              width: 50.w,
              height: 50.w,
            ),
          )
        : DecoratedBox(
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: SizedBox(
              height: 50.w,
              width: 50.w,
              child: FittedBox(
                child: Image.asset(
                  ImagesConstants.profile,
                  height: 50.w,
                  width: 50.w,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
  }

  void _goToMessagesView(UserModel data, BuildContext context) {
    final parameters = MessagesViewParameters(
      productDetailsModel: null,
      receivedUserName: data.name,
      receivedUserID: user.id.validate(),
      receivedMToken: data.mtoken ?? '',
      active: data.isOnline,
      receivedUserprofileImage: data.profileImage,
    );
    context.read<HomeCubit>().updateLastRoomEntered(user.id.validate());
    Navigator.pushNamed(context, AppRoutesConstants.messagesView, arguments: parameters);
  }
}

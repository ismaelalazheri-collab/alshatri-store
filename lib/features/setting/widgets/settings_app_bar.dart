import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/features/setting/data/profile_model.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/base_app_bar_clipper.dart';
import '../../../core/widgets/cache_image.dart';
import '../cubit/profile_cubit.dart';
import 'profile_bloc_consumer.dart';

class SettingsAppBar extends StatefulWidget {
  const SettingsAppBar({super.key});

  @override
  State<SettingsAppBar> createState() => _SettingsAppBarState();
}

class _SettingsAppBarState extends State<SettingsAppBar> {
  late ProfileCubit _profileCubit;
  @override
  void initState() {
    super.initState();

    _profileCubit = BlocProvider.of<ProfileCubit>(context);
    _profileCubit.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return _buildBodyContent(context);
  }

  ProfileBlocConsumer _buildBodyContent(BuildContext context) {
    return ProfileBlocConsumer(
      child: (profile) => BaseAppBarClipper(
        child: Padding(
          padding: EdgeInsets.only(
            right: defaultPadding.w,
            left: defaultPadding.w,
            top: context.padding.top,
            bottom: defaultPadding.h,
          ),
          child: SizedBox(
            height: context.height * (context.isSmallDevice ? 0.4 : 0.34),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 10.h,
                    children: [
                      SizedBox(height: defaultPadding.h),
                      Expanded(
                        child: DottedBorder(
                          borderType: BorderType.Circle,
                          strokeWidth: 1.5,
                          dashPattern: const [3],
                          radius: Radius.circular(15.r),
                          color: Colors.white,
                          child: _shouldShowAssetsImage(profile)
                              ? DecoratedBox(
                                  decoration: const BoxDecoration(shape: BoxShape.circle),
                                  child: Image.asset(
                                    ImagesConstants.profile,
                                    height: 150.w,
                                    width: 150.w,
                                  ),
                                )
                              : CacheImageWidget(
                                  url: profile.profileImage!,
                                  isCircleShimmer: true,
                                  shapeCircle: true,
                                  height: 150.w,
                                  fit: BoxFit.cover,
                                  width: 150.w,
                                ),
                        ),
                      ),
                      Wrap(
                        children: [
                          Text(
                            profile.name,
                            style: context.textTheme.titleLarge?.copyWith(color: AppColors.white),
                          ),
                        ],
                      ),
                      Text(
                        profile.email,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: const Color.fromARGB(255, 253, 254, 255).withValues(alpha: 0.9),
                          fontSize: 15.sp,
                        ),
                      ),
                      Text(
                        getPhoneNumber(profile.phoneNumber),
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: const Color.fromARGB(255, 253, 254, 255).withValues(alpha: 0.9),
                          fontSize: 15.sp,
                        ),
                      ),
                      SizedBox(height: 5.h),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Hero(
                    tag: 'editImage',
                    child: IconButton(
                      style: IconButton.styleFrom(backgroundColor: AppColors.secondColor),
                      onPressed: () => goToEditProfileView(context, profile),
                      icon: Icon(
                        AppIcons.editCircleFill,
                        size: defaultIconSize.w,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _shouldShowAssetsImage(ProfileModel profile) {
    return profile.profileImage.isEmptyOrNull ||
        getIt.get<FirebaseAuth>().currentUser == null ||
        getIt.get<UserHelper>().isUserLoggedIn() == false ||
        getIt.get<FirebaseAuth>().currentUser?.isAnonymous == true;
  }

  String getPhoneNumber(String? phoneNumber) {
    if (phoneNumber.isEmptyOrNull) return 'لم تقم بإضافة رقم الهاتف.';
    return "${phoneNumber!.split('-').first}-${phoneNumber.split('-').last.formatNumberWithSlash()}";
  }

  Future<void> goToEditProfileView(BuildContext context, ProfileModel profile) async {
    IsUserRegistered(
      context: context,
      onTap: () async {
        await Navigator.pushNamed(
          context,
          AppRoutesConstants.editProfileView,
          arguments: profile,
        ).then((result) {
          if (result is bool && result == true && context.mounted) {
            context.read<ProfileCubit>().getProfile();
          }
        });
      },
    );
  }
}

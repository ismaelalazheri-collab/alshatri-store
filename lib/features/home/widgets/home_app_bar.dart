import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/core/router/routes_manager.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/base_app_bar_clipper.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/constants/assets_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/is_user_registered.dart';
import '../../chat/cubit/chat_cubit.dart';
import '../../chat/views/chats_view.dart';
import '../../tools/cubit/tools_cubit.dart';
import '../../tools/views/widgets/tool_search_from_field.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key, required this.searchController});
  final SearchController searchController;
  @override
  Widget build(BuildContext context) {
    final name = getIt.get<UserHelper>().getUsername();
    return BlocProvider(
      create: (context) => getIt<ToolsCubit>(),
      child: BaseAppBarClipper(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
            child: Column(
              children: [
                Row(
                  children: [
                    if (getIt.get<UserHelper>().getImageUri().isEmptyOrNull)
                      Container(
                        height: 50.w,
                        width: 50.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(ImagesConstants.profile),
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      CacheImageWidget(
                        url: getIt.get<UserHelper>().getImageUri(),
                        fit: BoxFit.cover,
                        isCircleShimmer: true,
                        height: 50.w,
                        width: 50.w,
                        shapeCircle: true,
                      ),

                    SizedBox(width: 15.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DefaultSettings.appName,
                          style: context.textTheme.titleLarge?.copyWith(color: AppColors.white),
                        ),
                        Text(
                          name.isEmptyOrNull ? 'مرحباً بك عزيزي 👋' : '$name 👋',
                          style: context.textTheme.bodyLarge?.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      children: [
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.white.withValues(alpha: 0.1),
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutesConstants.servicesView),
                          icon: SvgPicture.asset(
                            ImagesConstants.services,
                            color: AppColors.white,
                            height: defaultIconSize.w - 5,
                            width: defaultIconSize.w - 5,
                          ),
                        ),
                        Text(
                          'الخدمات',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      children: [
                        IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.white.withValues(alpha: 0.1),
                          ),
                          onPressed: () => IsUserRegistered(
                            context: context,
                            onTap: () => Navigator.push(
                              context,
                              BlocProvider(
                                create: (context) => getIt<ChatCubit>(),
                                child: const ChatsView(),
                              ).withAnimation,
                            ),
                          ),
                          icon: SvgPicture.asset(
                            ImagesConstants.chatRoundFill,
                            color: AppColors.white,
                          ),
                        ),

                        Text(
                          'المحادثات',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: defaultPadding.h),
                ToolSearchFromField(
                  searchController: searchController,
                  toolsCubit: context.read<ToolsCubit>(),
                ),
                SizedBox(height: defaultPadding.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

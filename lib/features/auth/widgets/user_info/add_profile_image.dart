import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/assets_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/image/select_image_cubit/select_image_cubit.dart';
import '../../../../core/widgets/animations/scale_animation.dart';
import '../../../../core/widgets/cache_image.dart';
import '../../blocs/user_cubit/user_cubit.dart';

class AddProfileImage extends StatelessWidget {
  const AddProfileImage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectImageCubit, SelectImageState>(
      builder: (context, state) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: _buildProfileImage(context.width * .5, context),
            ),
            Positioned(
              bottom: 10,
              left: 0,
              child: Hero(
                tag: 'editImage',
                flightShuttleBuilder:
                    (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
                  return Material(
                    color: Colors.transparent,
                    shadowColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    child: toHeroContext.widget,
                  );
                },
                child: _buildCameraButton(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileImage(double size, BuildContext context) {
    final imageFile = context.read<SelectImageCubit>().file;
    if (imageFile != null) {
      if (imageFile.path.isNetworkImages()) {
        return CacheImageWidget(
          url: imageFile.path.validate(),
          fit: BoxFit.cover,
          height: size,
          width: size,
        );
      }
      return Image.file(
        context.read<SelectImageCubit>().file!,
        fit: BoxFit.cover,
        height: size,
        width: size,
      );
    } else {
      return Image.asset(
        ImagesConstants.profile,
        fit: BoxFit.cover,
        height: size,
        width: size,
      );
    }
  }
}

Widget _buildCameraButton(BuildContext context) {
  return ScaleAnimation(
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: () {
        context.read<SelectImageCubit>().pickImagesFromGallery(context).whenComplete(() {
          if (context.mounted) {
            context.read<UserCubit>().imageFile = context.read<SelectImageCubit>().file;
          }
        });
      },
      child: Container(
        height: 45.w,
        width: 45.w,
        decoration: BoxDecoration(
          color: context.isDark ? AppColors.cardDarkBackgroundColor : Colors.grey[300],
          shape: BoxShape.circle,
          border: Border.all(
            color: context.isDark ? Colors.grey : AppColors.white,
          ),
        ),
        child: Icon(
          AppIcons.cameraAdd,
          size: defaultIconSize,
          color: context.isDark ? Colors.grey : AppColors.black.withValues(alpha: 0.6),
        ),
      ),
    ),
  );
}

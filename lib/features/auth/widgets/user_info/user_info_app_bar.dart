import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/box_decoration.dart';
import '../../blocs/user_cubit/user_cubit.dart';

class UserInfoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UserInfoAppBar({super.key, required this.lengthItems, required this.userInfoCubit});
  final int lengthItems;
  final UserCubit userInfoCubit;
  @override
  Widget build(BuildContext context) {
    if (userInfoCubit.widthLineProgressIndicator == 0) {
      _onChangePages(context);
    }
    return AppBar(
      automaticallyImplyLeading: false,
      title: BlocConsumer<UserCubit, UserState>(
        listenWhen: (previous, current) => current is NextPageState,
        listener: (context, state) {
          if (state is NextPageState) {
            _onChangePages(context);
          }
        },
        buildWhen: (previous, current) => current is NextPageState,
        builder: (context, state) {
          return Stack(
            children: [
              Container(
                width: context.width,
                height: context.height / 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: AppColors.grey.withValues(alpha: 0.1),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: userInfoCubit.widthLineProgressIndicator,
                height: context.height / 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: AppColors.kPrimaryColor,
                  gradient: AppLinearGradient.gradient,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onChangePages(BuildContext context) {
    userInfoCubit.lengthPages = lengthItems;
    double widthWithPadding = (context.width - defaultPadding.w * 1.5) / userInfoCubit.lengthPages;

    userInfoCubit.widthLineProgressIndicator += widthWithPadding;
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

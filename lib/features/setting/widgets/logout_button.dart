import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/helpers/helper_shared_preferences.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animations/animation_dialog.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../auth/blocs/auth_cubit/auth_cubit.dart';
import 'list_tile_setting.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is SuccessSignOutState ||
          current is LoadingSignOutState ||
          current is ErrorSignOutState,
      listener: (context, state) {
        if (state is LoadingSignOutState) {
          context.showLoading();
        } else if (state is ErrorSignOutState) {
          context.hideLoading();
          CustomToast.showErrorToast(state.error);
        } else if (state is SuccessSignOutState) {
          context.hideLoading();
          getIt<CartCubit>().clearCart();
          HelperSharedPreferences.clear().whenComplete(() {
            if (context.mounted) {
              context.read<HomeCubit>().selectedIndex = 0;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutesConstants.signInView,
                (predicate) => false,
              );
            }
          });
        }
      },
      child: ListTileSetting(
        isLogoutButton: true,
        icon: AppIcons.logout,
        title: 'تسجيل خروج',
        onTap: () => IsUserRegistered(
            context: context,
            onTap: () {
              context.awesomeDialog(
                title: 'هل تريد تسجيل الخروج بالفعل؟',
                context: context,
                btnOkText: 'تسجيل خروج',
                dialogType: CustomDialogType.question,
                color: AppColors.errorDeepColor,
                btnOkOnPress: () => BlocProvider.of<AuthCubit>(context).signOut(),
              );
            }),
      ),
    );
  }
}

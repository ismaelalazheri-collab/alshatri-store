import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/helpers/helper_shared_preferences.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../home/cubit/home_cubit.dart';
import '../cubit/profile_cubit.dart';

class DeleteAccountBlocListener extends StatelessWidget {
  const DeleteAccountBlocListener({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          current is DeleteAccountLoadingState ||
          current is DeleteAccountSuccessState ||
          current is DeleteAccountErrorState,
      listener: (context, state) {
        if (state is DeleteAccountLoadingState) {
          context.showLoading();
        } else if (state is DeleteAccountSuccessState) {
          context.hideLoading();
          context.read<HomeCubit>().selectedIndex = 0;
          HelperSharedPreferences.clear().whenComplete(() {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutesConstants.signUpView,
                (route) => false,
              );
            }
          });
        } else if (state is DeleteAccountErrorState) {
          context.hideLoading();
          CustomToast.showErrorToast(state.error);
        }
      },
      child: child,
    );
  }
}

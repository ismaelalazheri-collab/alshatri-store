import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../core/widgets/custom_toast.dart';
import '../cubit/profile_cubit.dart';

class UpdateProfileBlocListener extends StatelessWidget {
  const UpdateProfileBlocListener({super.key, required this.child});

  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          current is UpdateProfileLoadingState ||
          current is UpdateProfileSuccessState ||
          current is UpdateProfileErrorState,
      listener: (context, state) {
        if (state is UpdateProfileLoadingState) {
          context.showLoading();
        } else if (state is UpdateProfileSuccessState) {
          context.hideLoading();
          bool isUpdatedProfile = true;
          Navigator.pop(context, isUpdatedProfile);
        } else if (state is UpdateProfileErrorState) {
          context.hideLoading();
          CustomToast.showErrorToast(state.error);
        }
      },
      child: child,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/auth/blocs/user_cubit/user_cubit.dart';

class UserInfoViewBlocListener extends StatelessWidget {
  const UserInfoViewBlocListener(
      {super.key, required this.onSuccessSaveUserInfo, required this.childWidget});
  final VoidCallback onSuccessSaveUserInfo;

  final Widget childWidget;
  @override
  Widget build(BuildContext context) {
    return BlocListener<UserCubit, UserState>(
      listenWhen: (previous, current) =>
          current is SuccessSaveUserInfo ||
          current is LoadingSaveUserInfo ||
          current is ErrorSaveUserInfo,
      listener: (context, state) {
        if (state is LoadingSaveUserInfo) {
          context.showLoading();
        }
        if (state is ErrorSaveUserInfo) {
          context.hideLoading();
          CustomToast.showErrorToast(state.error);
        }
        if (state is SuccessSaveUserInfo) {
          context.hideLoading();
          onSuccessSaveUserInfo.call();
        }
      },
      child: childWidget,
    );
  }
}

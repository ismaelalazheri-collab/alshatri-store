import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/widgets/custom_toast.dart';
import '../../cubit/tools_cubit.dart';

class ToolBlocListener extends StatelessWidget {
  const ToolBlocListener({
    super.key,
    required this.child,
    this.shouldBackToHomeView = false,
  });
  final Widget child;
  final bool shouldBackToHomeView;
  @override
  Widget build(BuildContext context) {
    return BlocListener<ToolsCubit, ToolsState>(
      child: child,
      listener: (context, state) {
        _onAddToolListener(state, context);
        _onUpdateToolListener(state, context);
        _onDeleteToolListener(state, context);
      },
    );
  }

  void _onAddToolListener(ToolsState state, BuildContext context) {
    if (state is AddToolLoadingState) {
      context.showLoading();
    } else if (state is AddToolSuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is AddToolErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onUpdateToolListener(ToolsState state, BuildContext context) {
    if (state is UpdateToolLoadingState) {
      context.showLoading();
    } else if (state is UpdateToolSuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is UpdateToolErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onDeleteToolListener(ToolsState state, BuildContext context) {
    if (state is DeleteToolLoadingState) {
      context.showLoading();
    } else if (state is DeleteToolSuccessState) {
      context.hideLoading();
      if (shouldBackToHomeView) {
        context.hideLoading(); // Back to home view after delete tool
      }
    } else if (state is DeleteToolErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }
}

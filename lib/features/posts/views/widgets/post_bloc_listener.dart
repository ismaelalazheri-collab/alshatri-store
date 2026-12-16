import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/extensions/context_extension.dart';

import '../../../../core/widgets/custom_toast.dart';
import '../../cubit/posts_cubit.dart';

class PostBlocListener extends StatelessWidget {
  const PostBlocListener({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return BlocListener<PostsCubit, PostsState>(
      child: child,
      listener: (context, state) {
        _onAddPostListener(state, context);
        _onUpdatePostListener(state, context);
        _onDeletePostListener(state, context);
      },
    );
  }

  void _onAddPostListener(PostsState state, BuildContext context) {
    if (state is AddPostLoadingState) {
      context.showLoading();
    } else if (state is AddPostSuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is AddPostErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onUpdatePostListener(PostsState state, BuildContext context) {
    if (state is UpdatePostLoadingState) {
      context.showLoading();
    } else if (state is UpdatePostSuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is UpdatePostErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onDeletePostListener(PostsState state, BuildContext context) {
    if (state is DeletePostLoadingState) {
      context.showLoading();
    } else if (state is DeletePostSuccessState) {
      context.hideLoading();
    } else if (state is DeletePostErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }
}

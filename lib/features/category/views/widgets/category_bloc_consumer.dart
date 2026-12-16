import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/custom_toast.dart';
import '../../cubit/category_cubit.dart';

class CategoryBlocConsumer extends StatelessWidget {
  const CategoryBlocConsumer({super.key, required this.child, this.shouldBackToHomeView = false});
  final Widget child;

  final bool shouldBackToHomeView;
  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryCubit, CategoryState>(
      child: child,
      listener: (context, state) {
        _onAddCategoryListener(state, context);
        _onUpdateCategoryListener(state, context);
        _onDeleteCategoryListener(state, context);
      },
    );
  }

  void _onAddCategoryListener(CategoryState state, BuildContext context) {
    if (state is AddCategoryLoadingState) {
      context.showLoading();
    } else if (state is AddCategorySuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is AddCategoryErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onUpdateCategoryListener(CategoryState state, BuildContext context) {
    if (state is UpdateCategoryLoadingState) {
      context.showLoading();
    } else if (state is UpdateCategorySuccessState) {
      context.hideLoading();
      Navigator.pop(context);
    } else if (state is UpdateCategoryErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }

  void _onDeleteCategoryListener(CategoryState state, BuildContext context) {
    if (state is DeleteCategoryLoadingState) {
      context.showLoading();
    } else if (state is DeleteCategorySuccessState) {
      context.hideLoading();
      if (shouldBackToHomeView) {
        context.hideLoading(); // Back to home view after delete tool
      }
    } else if (state is DeleteCategoryErrorState) {
      context.hideLoading();
      CustomToast.showErrorToast(state.error);
    }
  }
}

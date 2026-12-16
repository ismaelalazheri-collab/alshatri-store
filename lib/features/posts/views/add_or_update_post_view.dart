import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/services_locator.dart';
import '../../../core/utils/image/select_image_cubit/select_image_cubit.dart';
import '../../category/cubit/category_cubit.dart';
import '../cubit/posts_cubit.dart';
import '../data/post_model.dart';
import 'widgets/post_bloc_listener.dart';
import 'widgets/post_form.dart';
import 'widgets/post_image_picker_bottom_sheet.dart';

class AddOrUpdatePostView extends StatefulWidget {
  const AddOrUpdatePostView({super.key, this.post});
  final PostModel? post;

  @override
  State<AddOrUpdatePostView> createState() => _AddOrUpdatePostViewState();
}

class _AddOrUpdatePostViewState extends State<AddOrUpdatePostView> {
  late PostsCubit _postsCubit;
  late SelectImageCubit _selectImageCubit;

  final GlobalKey<FormState> _formKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    initSetup();
  }

  void initSetup() {
    _postsCubit = BlocProvider.of<PostsCubit>(context);
    _selectImageCubit = BlocProvider.of<SelectImageCubit>(context);
    _postsCubit.descriptionController = TextEditingController(text: widget.post?.description);

    if (widget.post != null) {
      _selectImageCubit.file = widget.post!.imageUrl != null ? File(widget.post!.imageUrl!) : null;
      _postsCubit.categoryTypeNotifier.value = widget.post!.category;
    }

    WidgetsBinding.instance.addPostFrameCallback((callback) {
      context.read<CategoryCubit>().getAllCategories();
    });
  }

  @override
  void dispose() {
    _postsCubit.categoryTypeNotifier.dispose();
    _postsCubit.descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomSheet: PostImagePickerBottomSheet(
        baseContext: context,
        selectImageCubit: _selectImageCubit,
      ),
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                backgroundColor: context.themeData.primaryColor,
              ),
              onPressed: _validateThenAddOrUpdate,
              child: Text(
                widget.post != null ? 'تعديل' : 'نشر',
                style: context.textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
        title: Text(
          widget.post != null ? 'تعديل عروض' : 'إضافة عروض',
          style: context.textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: PostBlocListener(
          child: Form(
            key: _formKey,
            child: PostForm(postsCubit: _postsCubit, selectImageCubit: _selectImageCubit),
          ),
        ),
      ),
    );
  }

  void _validateThenAddOrUpdate() {
    if (_postsCubit.descriptionController.text.isEmpty) {
      CustomToast.showErrorToast('أدخل وصف العروض');
    } else if (_selectImageCubit.file == null) {
      CustomToast.showErrorToast('اضف صورة العروض');
    } else if (_formKey.currentState!.validate()) {
      widget.post != null ? _updateTool() : _addTool();
    }
  }

  void _addTool() {
    final newFashion = PostModel(
      userImage: getIt.get<UserHelper>().getImageUri(),
      username: getIt.get<UserHelper>().getUsername(),
      timestamp: DateTime.now(),
      category: _postsCubit.categoryTypeNotifier.value,
      description: _postsCubit.descriptionController.text,
      imageUrl: _selectImageCubit.file?.path ?? '',
      userId: getIt.get<FirebaseAuth>().currentUser?.uid ?? '',
    );

    _postsCubit.addPost(newFashion);
  }

  void _updateTool() {
    final newFashion = PostModel(
      id: widget.post?.id,
      likes: widget.post!.likes,
      likedBy: widget.post!.likedBy,
      timestamp: widget.post!.timestamp,
      imageUrl: _selectImageCubit.file?.path ?? '',
      username: getIt.get<UserHelper>().getUsername(),
      category: _postsCubit.categoryTypeNotifier.value,
      userImage: getIt.get<UserHelper>().getImageUri(),
      description: _postsCubit.descriptionController.text,
      userId: getIt.get<FirebaseAuth>().currentUser?.uid ?? '',
    );

    _postsCubit.updatePost(newFashion, widget.post?.imageUrl);
  }
}

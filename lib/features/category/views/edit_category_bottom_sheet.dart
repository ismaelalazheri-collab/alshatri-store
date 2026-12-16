import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/core/widgets/select_image.dart';
import 'package:building_materials/core/widgets/simple_form_field.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class EditCategoryBottomSheet {
  static void show({
    required BuildContext context,
    required CategoryModel category,
    required CategoryCubit categoryCubit,
  }) {
    final nameController = TextEditingController(text: category.name);
    final selectImageCubit = SelectImageCubit();
    final imageString = category.image;
    if (imageString.isNotEmpty && imageString.startsWith('https')) {
      // If it's a network image, we'll show it in SelectImage widget
      // but won't set it as file until user picks a new one
    } else if (imageString.isNotEmpty) {
      selectImageCubit.file = File(imageString);
    }
    final formKey = GlobalKey<FormState>();

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            topBarTitle: Text(
              'تعديل القسم',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: () {
                nameController.dispose();
                selectImageCubit.close();
                Navigator.of(modalSheetContext).pop();
              },
            ),
            child: BlocProvider.value(
              value: categoryCubit,
              child: BlocProvider.value(
                value: selectImageCubit,
                child: _EditCategoryBottomSheetContent(
                  category: category,
                  nameController: nameController,
                  formKey: formKey,
                  onClose: () {
                    nameController.dispose();
                    selectImageCubit.close();
                    Navigator.of(modalSheetContext).pop();
                  },
                ),
              ),
            ),
          ),
        ];
      },
    );
  }
}

class _EditCategoryBottomSheetContent extends StatefulWidget {
  final CategoryModel category;
  final TextEditingController nameController;
  final GlobalKey<FormState> formKey;
  final VoidCallback onClose;

  const _EditCategoryBottomSheetContent({
    required this.category,
    required this.nameController,
    required this.formKey,
    required this.onClose,
  });

  @override
  State<_EditCategoryBottomSheetContent> createState() => _EditCategoryBottomSheetContentState();
}

class _EditCategoryBottomSheetContentState extends State<_EditCategoryBottomSheetContent> {
  late CategoryCubit _categoryCubit;
  late SelectImageCubit _selectImageCubit;
  bool _shouldCloseOnGetSuccess = false;

  @override
  void initState() {
    super.initState();
    _categoryCubit = context.read<CategoryCubit>();
    _selectImageCubit = context.read<SelectImageCubit>();
    _categoryCubit.nameCategoryController = widget.nameController;
  }

  void _validateAndUpdate() {
    // Check if user selected a new image or keep the old one
    final imagePath = _selectImageCubit.file?.path ?? widget.category.image;
    if (imagePath.isEmpty) {
      CustomToast.showErrorToast('اضف صورة القسم');
    } else if (widget.formKey.currentState!.validate()) {
      final updatedCategory = CategoryModel(
        id: widget.category.id,
        name: _categoryCubit.nameCategoryController.text,
        image: imagePath,
        parentCategoryId: widget.category.parentCategoryId,
        order: widget.category.order,
        ownerId: widget.category.ownerId,
      );
      final oldImageString = widget.category.image;
      final oldCategoryName = widget.category.name;
      // Check if user selected a new image (file path is different from old image)
      final hasNewImage =
          _selectImageCubit.file != null &&
          (_selectImageCubit.file!.path != oldImageString || oldImageString.startsWith('https'));
      // Always pass oldCategoryName so tools can be updated if name changed
      _categoryCubit.updateCategory(
        updatedCategory,
        hasNewImage && oldImageString.isNotEmpty ? oldImageString : null,
        oldCategoryName: oldCategoryName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryCubit, CategoryState>(
      listenWhen: (previous, current) =>
          current is UpdateCategoryLoadingState ||
          current is UpdateCategorySuccessState ||
          current is UpdateCategoryErrorState ||
          (current is GetCategorySuccessState && _shouldCloseOnGetSuccess),
      listener: (context, state) {
        if (state is UpdateCategoryLoadingState) {
          context.showLoading();
        } else if (state is UpdateCategorySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم تحديث القسم بنجاح');
          // Mark that we should close when GetCategorySuccessState is emitted
          _shouldCloseOnGetSuccess = true;
          // Refresh categories list - will close when GetCategorySuccessState is emitted
          _categoryCubit.getAllCategories();
        } else if (state is GetCategorySuccessState && _shouldCloseOnGetSuccess) {
          // Close bottom sheet after categories list is updated
          _shouldCloseOnGetSuccess = false;
          if (mounted) {
            widget.onClose();
          }
        } else if (state is UpdateCategoryErrorState) {
          context.hideLoading();
          _shouldCloseOnGetSuccess = false;
          CustomToast.showErrorToast(state.error);
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          defaultPadding.w,
          defaultPadding.h,
          defaultPadding.w,
          defaultPadding.h,
        ),
        child: Form(
          key: widget.formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SelectImage(image: widget.category.image, titleImage: 'صورة القسم'),
                SizedBox(height: defaultPadding.h),
                SimpleFormField(
                  hintText: 'أدخل اسم القسم',
                  productController: _categoryCubit.nameCategoryController,
                  validator: (value) => _categoryCubit.validateNameCategory(),
                  maxLength: 30,
                ),
                SizedBox(height: defaultPadding.h * 2),
                CustomButton(onPressed: _validateAndUpdate, label: 'حفظ'),
                SizedBox(height: defaultPadding.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


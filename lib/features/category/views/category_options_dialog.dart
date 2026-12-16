import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/category/cubit/category_cubit.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/category/views/edit_category_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class CategoryOptionsDialog {
  static void show({
    required BuildContext context,
    required CategoryModel category,
    required CategoryCubit categoryCubit,
  }) {
    // Save the original context to use it after dialog closes
    final originalContext = context;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) => WoltModalType.dialog(),
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            topBarTitle: Text(
              'خيارات القسم',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: () {
                Navigator.of(modalSheetContext).pop();
              },
            ),
            child: BlocProvider.value(
              value: categoryCubit,
              child: _CategoryOptionsDialogContent(
                category: category,
                originalContext: originalContext,
                onClose: () {
                  Navigator.of(modalSheetContext).pop();
                },
              ),
            ),
          ),
        ];
      },
    );
  }
}

class _CategoryOptionsDialogContent extends StatefulWidget {
  final CategoryModel category;
  final BuildContext originalContext;
  final VoidCallback onClose;

  const _CategoryOptionsDialogContent({
    required this.category,
    required this.originalContext,
    required this.onClose,
  });

  @override
  State<_CategoryOptionsDialogContent> createState() => _CategoryOptionsDialogContentState();
}

class _CategoryOptionsDialogContentState extends State<_CategoryOptionsDialogContent> {
  late CategoryCubit _categoryCubit;
  bool _shouldCloseOnGetSuccess = false;

  @override
  void initState() {
    super.initState();
    _categoryCubit = context.read<CategoryCubit>();
  }

  bool _isOwner() {
    final currentUserId = _categoryCubit.auth.currentUser?.uid;
    return currentUserId != null && currentUserId == widget.category.ownerId;
  }

  void _handleEdit() {
    widget.onClose();
    // Wait a bit for the dialog to close before opening the edit sheet
    Future.delayed(const Duration(milliseconds: 400), () {
      // Use the original context instead of widget context
      if (widget.originalContext.mounted) {
        EditCategoryBottomSheet.show(
          context: widget.originalContext,
          category: widget.category,
          categoryCubit: _categoryCubit,
        );
      }
    });
  }

  void _handleDelete() {
    _categoryCubit.deleteCategory(
      categoryImage: widget.category.image,
      categoryId: widget.category.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryCubit, CategoryState>(
      listenWhen: (previous, current) =>
          current is DeleteCategoryLoadingState ||
          current is DeleteCategorySuccessState ||
          current is DeleteCategoryErrorState ||
          (current is GetCategorySuccessState && _shouldCloseOnGetSuccess),
      listener: (context, state) {
        if (state is DeleteCategoryLoadingState) {
          context.showLoading();
        } else if (state is DeleteCategorySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم حذف القسم بنجاح');
          // Mark that we should close when GetCategorySuccessState is emitted
          _shouldCloseOnGetSuccess = true;
          // Refresh categories list - will close when GetCategorySuccessState is emitted
          _categoryCubit.getAllCategories();
        } else if (state is GetCategorySuccessState && _shouldCloseOnGetSuccess) {
          // Close dialog after categories list is updated
          _shouldCloseOnGetSuccess = false;
          if (mounted) {
            widget.onClose();
          }
        } else if (state is DeleteCategoryErrorState) {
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Image
              Center(
                child: Container(
                  width: 120.w,
                  height: 120.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: AppBorder.border(context),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: CacheImageWidget(url: widget.category.image, fit: BoxFit.cover),
                  ),
                ),
              ),
              SizedBox(height: defaultPadding.h * 2),
              // Category Name
              Text(
                widget.category.name,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: defaultPadding.h * 0.5),
              // Category Description
              Text(
                'هذا هو القسم: ${widget.category.name}',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.customColors?.blackAndWhite?.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: defaultPadding.h * 2),
              // Show edit and delete buttons only if user is the owner
              if (_isOwner()) ...[
                // Edit Button
                CustomButton(onPressed: _handleEdit, label: 'تعديل القسم'),
                SizedBox(height: defaultPadding.h),
                // Delete Button
                CustomButton.warning(onPressed: _handleDelete, label: 'حذف القسم'),
              ] else ...[
                // Show message if user is not the owner
                Text(
                  'يمكن فقط لمالك القسم تعديله أو حذفه',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.customColors?.blackAndWhite?.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              SizedBox(height: defaultPadding.h),
            ],
          ),
        ),
      ),
    );
  }
}


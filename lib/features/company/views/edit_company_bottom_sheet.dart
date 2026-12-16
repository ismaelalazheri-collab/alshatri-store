import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/core/widgets/select_image.dart';
import 'package:building_materials/core/widgets/simple_form_field.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class EditCompanyBottomSheet {
  static void show({
    required BuildContext context,
    required CompanyModel company,
    required CompanyCubit companyCubit,
  }) {
    final nameController = TextEditingController(text: company.name);
    final selectImageCubit = SelectImageCubit();
    final imageString = company.image;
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
              'تعديل الشركة',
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
              value: companyCubit,
              child: BlocProvider.value(
                value: selectImageCubit,
                child: _EditCompanyBottomSheetContent(
                  company: company,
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

class _EditCompanyBottomSheetContent extends StatefulWidget {
  final CompanyModel company;
  final TextEditingController nameController;
  final GlobalKey<FormState> formKey;
  final VoidCallback onClose;

  const _EditCompanyBottomSheetContent({
    required this.company,
    required this.nameController,
    required this.formKey,
    required this.onClose,
  });

  @override
  State<_EditCompanyBottomSheetContent> createState() => _EditCompanyBottomSheetContentState();
}

class _EditCompanyBottomSheetContentState extends State<_EditCompanyBottomSheetContent> {
  late CompanyCubit _companyCubit;
  late SelectImageCubit _selectImageCubit;
  bool _shouldCloseOnGetSuccess = false;

  @override
  void initState() {
    super.initState();
    _companyCubit = context.read<CompanyCubit>();
    _selectImageCubit = context.read<SelectImageCubit>();
    _companyCubit.nameCompanyController = widget.nameController;
  }

  void _validateAndUpdate() {
    // Check if user selected a new image or keep the old one
    final imagePath = _selectImageCubit.file?.path ?? widget.company.image;
    if (imagePath.isEmpty) {
      CustomToast.showErrorToast('اضف صورة الشركة');
    } else if (widget.formKey.currentState!.validate()) {
      final updatedCompany = CompanyModel(
        id: widget.company.id,
        name: _companyCubit.nameCompanyController.text,
        image: imagePath,
        ownerId: widget.company.ownerId,
      );
      final oldImageString = widget.company.image;
      final oldCompanyName = widget.company.name;
      // Check if user selected a new image (file path is different from old image)
      final hasNewImage =
          _selectImageCubit.file != null &&
          (_selectImageCubit.file!.path != oldImageString || oldImageString.startsWith('https'));
      // Always pass oldCompanyName so categories can be updated if name changed
      _companyCubit.updateCompany(
        updatedCompany,
        hasNewImage && oldImageString.isNotEmpty ? oldImageString : null,
        oldCompanyName: oldCompanyName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CompanyCubit, CompanyState>(
      listenWhen: (previous, current) =>
          current is UpdateCompanyLoadingState ||
          current is UpdateCompanySuccessState ||
          current is UpdateCompanyErrorState ||
          (current is GetCompanySuccessState && _shouldCloseOnGetSuccess),
      listener: (context, state) {
        if (state is UpdateCompanyLoadingState) {
          context.showLoading();
        } else if (state is UpdateCompanySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم تحديث الشركة بنجاح');
          // Mark that we should close when GetCompanySuccessState is emitted
          _shouldCloseOnGetSuccess = true;
          // Refresh companies list - will close when GetCompanySuccessState is emitted
          _companyCubit.getAllCompanies();
        } else if (state is GetCompanySuccessState && _shouldCloseOnGetSuccess) {
          // Close bottom sheet after companies list is updated
          _shouldCloseOnGetSuccess = false;
          if (mounted) {
            widget.onClose();
          }
        } else if (state is UpdateCompanyErrorState) {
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
                SelectImage(image: widget.company.image, titleImage: 'صورة الشركة'),
                SizedBox(height: defaultPadding.h),
                SimpleFormField(
                  hintText: 'أدخل اسم الشركة',
                  productController: _companyCubit.nameCompanyController,
                  validator: (value) => _companyCubit.validateNameCompany(),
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

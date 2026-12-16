import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/back_icon_button.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/company/cubit/company_cubit.dart';
import 'package:building_materials/features/company/data/company_model.dart';
import 'package:building_materials/features/company/views/edit_company_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class CompanyOptionsDialog {
  static void show({
    required BuildContext context,
    required CompanyModel company,
    required CompanyCubit companyCubit,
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
              'خيارات الشركة',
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
              value: companyCubit,
              child: _CompanyOptionsDialogContent(
                company: company,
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

class _CompanyOptionsDialogContent extends StatefulWidget {
  final CompanyModel company;
  final BuildContext originalContext;
  final VoidCallback onClose;

  const _CompanyOptionsDialogContent({
    required this.company,
    required this.originalContext,
    required this.onClose,
  });

  @override
  State<_CompanyOptionsDialogContent> createState() => _CompanyOptionsDialogContentState();
}

class _CompanyOptionsDialogContentState extends State<_CompanyOptionsDialogContent> {
  late CompanyCubit _companyCubit;
  bool _shouldCloseOnGetSuccess = false;

  @override
  void initState() {
    super.initState();
    _companyCubit = context.read<CompanyCubit>();
  }

  bool _isOwner() {
    final currentUserId = _companyCubit.auth.currentUser?.uid;
    return currentUserId != null && currentUserId == widget.company.ownerId;
  }

  void _handleEdit() {
    widget.onClose();
    // Wait a bit for the dialog to close before opening the edit sheet
    Future.delayed(const Duration(milliseconds: 400), () {
      // Use the original context instead of widget context
      if (widget.originalContext.mounted) {
        EditCompanyBottomSheet.show(
          context: widget.originalContext,
          company: widget.company,
          companyCubit: _companyCubit,
        );
      }
    });
  }

  void _handleDelete() {
    _companyCubit.deleteCompany(companyImage: widget.company.image, companyId: widget.company.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CompanyCubit, CompanyState>(
      listenWhen: (previous, current) =>
          current is DeleteCompanyLoadingState ||
          current is DeleteCompanySuccessState ||
          current is DeleteCompanyErrorState ||
          (current is GetCompanySuccessState && _shouldCloseOnGetSuccess),
      listener: (context, state) {
        if (state is DeleteCompanyLoadingState) {
          context.showLoading();
        } else if (state is DeleteCompanySuccessState) {
          context.hideLoading();
          CustomToast.showDefaultToast('تم حذف الشركة بنجاح');
          // Mark that we should close when GetCompanySuccessState is emitted
          _shouldCloseOnGetSuccess = true;
          // Refresh companies list - will close when GetCompanySuccessState is emitted
          _companyCubit.getAllCompanies();
        } else if (state is GetCompanySuccessState && _shouldCloseOnGetSuccess) {
          // Close dialog after companies list is updated
          _shouldCloseOnGetSuccess = false;
          if (mounted) {
            widget.onClose();
          }
        } else if (state is DeleteCompanyErrorState) {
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
              // Company Image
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
                    child: CacheImageWidget(url: widget.company.image, fit: BoxFit.cover),
                  ),
                ),
              ),
              SizedBox(height: defaultPadding.h * 2),
              // Company Name
              Text(
                widget.company.name,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: defaultPadding.h * 0.5),
              // Company Description
              Text(
                'هذه هي الشركة: ${widget.company.name}',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.customColors?.blackAndWhite?.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: defaultPadding.h * 2),
              // Show edit and delete buttons only if user is the owner
              if (_isOwner()) ...[
                // Edit Button
                CustomButton(onPressed: _handleEdit, label: 'تعديل الشركة'),
                SizedBox(height: defaultPadding.h),
                // Delete Button
                CustomButton.warning(onPressed: _handleDelete, label: 'حذف الشركة'),
              ] else ...[
                // Show message if user is not the owner
                Text(
                  'يمكن فقط لمالك الشركة تعديلها أو حذفها',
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

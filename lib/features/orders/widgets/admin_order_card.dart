import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/widgets/custom_text_form_field.dart';
import 'package:building_materials/features/orders/data/order_model.dart';
import 'package:building_materials/features/orders/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/back_icon_button.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../orders/cubit/admin_orders_cubit.dart';

class AdminOrderCard extends StatefulWidget {
  final OrderModel order;

  const AdminOrderCard({super.key, required this.order});

  @override
  State<AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<AdminOrderCard> {
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _confirmationNoteController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    _confirmationNoteController.dispose();
    super.dispose();
  }

  void _showConfirmDialog() {
    _confirmationNoteController.clear();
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
              'تأكيد الطلب',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أضف ملاحظة للعميل (اختياري)',
                    style: modalSheetContext.textTheme.titleMedium,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'يمكنك إضافة ملاحظة تظهر للعميل عند تأكيد الطلب، مثل موعد التوصيل أو تعليمات إضافية.',
                    style: modalSheetContext.textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                  SizedBox(height: 16.h),
                  CustomTextFormField(
                    controller: _confirmationNoteController,
                    hintText: 'الملاحظة للعميل...',
                    maxLines: 4,
                    textAlign: TextAlign.start,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          label: 'إلغاء',
                          onPressed: () => Navigator.of(modalSheetContext).pop(),
                          backgroundColor: Colors.grey.shade300,
                          labelStyle: modalSheetContext.textTheme.titleMedium?.copyWith(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: CustomButton(
                          label: 'تأكيد الطلب',
                          onPressed: () {
                            final note = _confirmationNoteController.text.trim();
                            context.read<AdminOrdersCubit>().updateOrderStatus(
                                  widget.order.id!,
                                  'confirmed',
                                  confirmationNote: note.isEmpty ? null : note,
                                );
                            Navigator.of(modalSheetContext).pop();
                          },
                          backgroundColor: AppColors.kPrimaryColor,
                          labelStyle: modalSheetContext.textTheme.titleMedium?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ];
      },
    );
  }

  void _showRejectDialog() {
    _reasonController.clear();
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
              'رفض الطلب',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: CustomBackIconButton(
              enableBorder: false,
              icon: Icons.close,
              iconColor: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: modalSheetContext.themeData.cardColor,
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أدخل سبب الرفض',
                    style: modalSheetContext.textTheme.titleMedium,
                  ),
                  SizedBox(height: 16.h),
                  CustomTextFormField(
                    controller: _reasonController,
                    hintText: 'سبب الرفض...',
                    maxLines: 4,
                    textAlign: TextAlign.start,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          label: 'إلغاء',
                          onPressed: () => Navigator.of(modalSheetContext).pop(),
                          backgroundColor: Colors.grey.shade300,
                          labelStyle: modalSheetContext.textTheme.titleMedium?.copyWith(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: CustomButton.warning(
                          label: 'رفض الطلب',
                          onPressed: () {
                            if (_reasonController.text.trim().isEmpty) {
                              CustomToast.showErrorToast('يرجى إدخال سبب الرفض');
                              return;
                            }
                            context.read<AdminOrdersCubit>().updateOrderStatus(
                                  widget.order.id!,
                                  'cancelled',
                                  reasonForRejection: _reasonController.text.trim(),
                                );
                            Navigator.of(modalSheetContext).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Column(
        children: [
          OrderCard(
            order: widget.order,
            showCustomerDetails: true,
            showCancelButton: false,
            showWhatsAppSupportPrompt: false,
          ),
          if (widget.order.status == 'pending') ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'رفض الطلب',
                    onPressed: _showRejectDialog,
                    backgroundColor: Colors.red.shade400,
                    labelStyle: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomButton(
                    label: 'قبول الطلب',
                    onPressed: _showConfirmDialog,
                    backgroundColor: AppColors.kPrimaryColor,
                    labelStyle: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (widget.order.status == 'cancelled' && widget.order.reasonForRejection != null) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.red.shade700, size: 20.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سبب الرفض:',
                          style: context.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          widget.order.reasonForRejection!,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.red.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (widget.order.status == 'confirmed' && widget.order.confirmationNote != null && widget.order.confirmationNote!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.kPrimaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.kPrimaryColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_outline, color: AppColors.kPrimaryColor, size: 20.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملاحظة التأكيد:',
                          style: context.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.kPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          widget.order.confirmationNote!,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}


import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/helpers/get_owner_and_contact.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/services/launch_uri.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/color_hex.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/core/widgets/icon_button_gradient.dart';
import 'package:building_materials/features/orders/cubit/orders_cubit.dart';
import 'package:building_materials/features/orders/data/order_item_model.dart';
import 'package:building_materials/features/orders/data/order_model.dart';
import 'package:building_materials/features/setting/data/profile_model.dart';
import 'package:building_materials/features/setting/data/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool showCustomerDetails;
  final bool showCancelButton;

  const OrderCard({
    super.key,
    required this.order,
    this.showCustomerDetails = false,
    this.showCancelButton = true,
    this.showWhatsAppSupportPrompt = true,
  });

  /// صف الواتساب لتأكيد الطلب (للعميل). يُعطّل في واجهة المدير.
  final bool showWhatsAppSupportPrompt;

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'تم التأكيد';
      case 'delivered':
        return 'تم التسليم';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return AppColors.kPrimaryColor;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd hh:mm a', 'ar');

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.customColors?.formColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'طلب #${order.id?.substring(0, 8) ?? ''}',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: _getStatusColor(order.status), width: 1),
                ),
                child: Text(
                  _getStatusText(order.status),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(order.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            dateFormat.format(order.timestamp),
            style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          SizedBox(height: 8.h),
          if (order.status == 'pending') ...[
            const Text(
              'عادة مايستغرق تأكيد الطلب والموافقه عليه خلال خمس دقائق ويتم توصيل الطلب خلال 6 ساعات كحد اقصى',
            ),
          ],
          if (showWhatsAppSupportPrompt) ...[
            SizedBox(height: 12.h),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => LaunchUri().launchWhatsApp(DefaultSettings.companyWhatsappNumber),
                borderRadius: BorderRadius.circular(10.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: const BoxDecoration(
                          color: Color(0xFF25D366),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          ImagesConstants.whatsapp,
                          height: 24.w,
                          width: 24.w,
                          color: AppColors.white,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'تواصل مع خدمة العملاء لتاكيد طلبك',
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (order.status == 'confirmed' &&
              order.confirmationNote != null &&
              order.confirmationNote!.isNotEmpty) ...[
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
                          'ملاحظة من البائع:',
                          style: context.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.kPrimaryColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          order.confirmationNote!,
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (showCustomerDetails) ...[
            SizedBox(height: 12.h),
            Divider(
              color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
            ),
            SizedBox(height: 12.h),
            _CustomerDetailsWidget(order: order),
            SizedBox(height: 12.h),
          ],
          SizedBox(height: 12.h),
          Divider(color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2)),
          SizedBox(height: 12.h),
          ...order.items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _OrderItemWidget(item: item),
            ),
          ),
          SizedBox(height: 12.h),
          Divider(color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2)),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('طريقة الدفع:', style: context.textTheme.bodyMedium),
              Text(
                order.paymentMethod.title,
                style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (order.customerLocation != null && order.customerLocation!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('موقع التوصيل:', style: context.textTheme.bodyMedium),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    order.customerLocation!,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('المجموع الفرعي:', style: context.textTheme.bodyMedium),
              Text(
                '${order.subtotal.toStringAsFixed(2)} ${order.currency.hint}',
                style: context.textTheme.bodyMedium,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الضريبة (15%):', style: context.textTheme.bodyMedium),
              Text(
                '${order.tax.toStringAsFixed(2)} ${order.currency.hint}',
                style: context.textTheme.bodyMedium,
              ),
            ],
          ),
          // SizedBox(height: 4.h),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text('رسوم التوصيل:', style: context.textTheme.bodyMedium),
          //     Text(
          //       order.deliveryFee == 0.0
          //           ? 'مجاني'
          //           : '${order.deliveryFee.toStringAsFixed(2)} ${order.currency.hint}',
          //       style: context.textTheme.bodyMedium,
          //     ),
          //   ],
          // ),
          SizedBox(height: 12.h),
          Divider(color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2)),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المجموع الإجمالي:',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${order.total.toStringAsFixed(2)} ${order.currency.hint}',
                style: context.textTheme.titleLarge?.copyWith(
                  color: AppColors.kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // Show cancel button for pending orders when showCancelButton is true
          if (showCancelButton && order.status == 'pending') ...[
            SizedBox(height: 16.h),
            Divider(
              color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
            ),
            SizedBox(height: 12.h),
            CustomButton.warning(
              label: 'إلغاء الطلب',
              onPressed: () => _showCancelOrderDialog(context, order),
            ),
          ],
        ],
      ),
    );
  }

  void _showCancelOrderDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('إلغاء الطلب', style: context.textTheme.titleLarge),
        content: Text('هل أنت متأكد من إلغاء هذا الطلب؟', style: context.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('إلغاء', style: context.textTheme.bodyMedium),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await context.read<OrdersCubit>().cancelOrder(order.id!);
            },
            child: Text('تأكيد', style: context.textTheme.bodyMedium?.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _OrderItemWidget extends StatelessWidget {
  final OrderItemModel item;

  const _OrderItemWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CacheImageWidget(
              url: item.productImage,
              fit: BoxFit.cover,
              width: 60.w,
              height: 60.w,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.selectedSubTool != null) ...[
                SizedBox(height: 6.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: context.themeData.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: context.themeData.primaryColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 14.sp,
                            color: context.themeData.primaryColor,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'الصنف: ${item.selectedSubTool!.name}',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.themeData.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (item.selectedSubTool!.description.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          item.selectedSubTool!.description,
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (item.selectedSubTool!.quantity > 0) ...[
                        SizedBox(height: 4.h),
                        Text(
                          'الكمية المتاحة: ${item.selectedSubTool!.quantity}',
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (item.selectedColors.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الألوان المختارة: ',
                      style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                    SizedBox(width: 8.w),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: item.selectedColors.map((colorHex) {
                        return Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: HexColor(colorHex),
                            border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 4.h),
              Row(
                children: [
                  Text(
                    'الكمية: ${item.quantity}',
                    style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'السعر: ${(item.price * item.quantity).toStringAsFixed(2)} ${item.currencyType.hint}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.kPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomerDetailsWidget extends StatelessWidget {
  final OrderModel order;

  const _CustomerDetailsWidget({required this.order});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProfileModel?>(
      future: getIt<BaseProfileRepository>().getProfile(order.userId).then((response) {
        if (response is Success) {
          return response.success;
        }
        return null;
      }),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Text(
            !snapshot.hasData ? 'لا يوجد بيانات' : snapshot.error?.toString() ?? 'حدث خطأ ما',
          );
        }

        final profile = snapshot.data!;
        final phoneNumber = profile.phoneNumber ?? '';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تفاصيل العميل',
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                if (profile.profileImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CacheImageWidget(
                      url: profile.profileImage!,
                      width: 50.w,
                      height: 50.w,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.person, size: 30.sp),
                  ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (phoneNumber.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          phoneNumber,
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                if (phoneNumber.isNotEmpty) ...[
                  SizedBox(width: 8.w),
                  IconButtonGradient(
                    size: Size(40.w, 40.w),
                    enableLinearGradient: false,
                    backgroundColor: context.customColors!.formColor,
                    iconColor: AppColors.kPrimaryColor,
                    icon: AppIcons.callFill,
                    onTap: () => LaunchUri().makePhoneCall(phoneNumber),
                  ),
                  SizedBox(width: 8.w),
                  IconButtonGradient(
                    size: Size(40.w, 40.w),
                    enableLinearGradient: false,
                    backgroundColor: context.customColors!.formColor,
                    iconColor: const Color(0xFF25D366),
                    icon: Icons.chat,
                    onTap: () {
                      if (phoneNumber.length < 3) {
                        CustomToast.showErrorToast('العميل لم يقم بإضافة رقم هاتفه');
                      } else {
                        LaunchUri().launchWhatsApp(phoneNumber);
                      }
                    },
                  ),
                ],

                SizedBox(width: 8.w),
                IconButtonGradient(
                  size: Size(40.w, 40.w),
                  enableLinearGradient: false,
                  backgroundColor: context.customColors!.formColor,
                  iconColor: AppColors.kPrimaryColor,
                  icon: Icons.message,
                  onTap: () {
                    ChattingWithOwnerProduct(
                      userId: order.userId,
                      context: context,
                      productDetailsModel: null,
                    ).chattingWithOwner();
                  },
                ),
              ],
            ),
            if (order.status == 'cancelled' && order.reasonForRejection != null) ...[
              SizedBox(height: 20.h),
              _buildNote(context),
            ],
          ],
        );
      },
    );
  }

  Container _buildNote(BuildContext context) {
    return Container(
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
          Column(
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
                order.reasonForRejection!,
                style: context.textTheme.bodySmall?.copyWith(color: Colors.red.shade900),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

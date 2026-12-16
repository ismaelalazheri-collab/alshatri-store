import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

class OrderSummary extends StatelessWidget {
  final CartCubit cubit;

  const OrderSummary({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final subtotal = cubit.getSubtotal();
    final tax = cubit.getTax();
    // final deliveryFee = cubit.getDeliveryFee();
    final total = cubit.getTotal();
    final currency = cubit.getPrimaryCurrency();
    final isFreeDelivery = cubit.isFreeDelivery();

    return Container(
      padding: EdgeInsets.all(defaultPadding.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Column(
        children: [
          SummaryRow(
            label: 'المجموع الفرعي',
            value: '${subtotal.toStringAsFixed(2)} ${currency.hint}',
            context: context,
          ),
          SizedBox(height: 8.h),
          SummaryRow(
            label: 'الضريبة (15%)',
            value: '${tax.toStringAsFixed(2)} ${currency.hint}',
            context: context,
          ),
          // SizedBox(height: 8.h),
          // SummaryRow(
          //   label: 'رسوم التوصيل',
          //   value: isFreeDelivery
          //       ? 'مجاني'
          //       : '${deliveryFee.toStringAsFixed(2)} ${currency.hint}',
          //   context: context,
          // ),
          if (isFreeDelivery) ...[
            SizedBox(height: 4.h),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'التوصيل مجاني للطلبات التي تزيد عن 1000 ر.س',
                style: context.textTheme.bodySmall?.copyWith(color: AppColors.kPrimaryColor),
              ),
            ),
          ],
          SizedBox(height: 12.h),
          Divider(
            color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
            height: 1,
          ),
          SizedBox(height: 12.h),
          SummaryRow(
            label: 'المجموع الإجمالي',
            value: '${total.toStringAsFixed(2)} ${currency.hint}',
            context: context,
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final BuildContext context;
  final bool isTotal;

  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    required this.context,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.textTheme.bodyMedium),
        Text(
          value,
          style: isTotal
              ? context.textTheme.titleLarge?.copyWith(
                  color: AppColors.kPrimaryColor,
                  fontWeight: FontWeight.bold,
                )
              : context.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

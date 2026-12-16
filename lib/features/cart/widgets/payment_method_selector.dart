import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentMethodSelector extends StatelessWidget {
  final CartCubit cubit;

  const PaymentMethodSelector({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      bloc: cubit,
      builder: (context, state) {
        final selectedMethod = cubit.selectedPaymentMethod;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'طريقة الدفع',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              _PaymentMethodOption(
                title: PaymentMethod.bankTransfer.title,
                isSelected: selectedMethod == PaymentMethod.bankTransfer,
                onTap: () => cubit.setPaymentMethod(PaymentMethod.bankTransfer),
              ),
              SizedBox(height: 8.h),
              _PaymentMethodOption(
                title: PaymentMethod.cashOnDelivery.title,
                isSelected: selectedMethod == PaymentMethod.cashOnDelivery,
                onTap: () => cubit.setPaymentMethod(PaymentMethod.cashOnDelivery),
              ),
              SizedBox(height: 8.h),
              _PaymentMethodOption(
                title: PaymentMethod.bankCard.title,
                isSelected: selectedMethod == PaymentMethod.bankCard,
                onTap: () => cubit.setPaymentMethod(PaymentMethod.bankCard),
              ),
              SizedBox(height: 8.h),
              _TabbyTamaraPaymentOption(
                isSelected: selectedMethod == PaymentMethod.tabbyTamara,
                onTap: () => cubit.setPaymentMethod(PaymentMethod.tabbyTamara),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabbyTamaraPaymentOption extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _TabbyTamaraPaymentOption({required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimaryColor.withValues(alpha: 0.1)
              : context.customColors?.formColor,
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimaryColor
                : (context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2)),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            _PaymentRadioDot(isSelected: isSelected),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    PaymentMethod.tabbyTamara.title,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.kPrimaryColor : null,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  if (PaymentMethod.tabbyTamara.subtitle != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      PaymentMethod.tabbyTamara.subtitle!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.themeData.colorScheme.onSurface.withValues(alpha: 0.55),
                        height: 1.3,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _BnplBrandLogo(assetPath: ImagesConstants.tamaraLogo),
                SizedBox(width: 6.w),
                const _BnplBrandLogo(assetPath: ImagesConstants.tabbyLogo),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodOption({required this.title, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimaryColor.withValues(alpha: 0.1)
              : context.customColors?.formColor,
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimaryColor
                : (context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2)),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            _PaymentRadioDot(isSelected: isSelected),
            SizedBox(width: 12.w),
            Text(
              title,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.kPrimaryColor : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentRadioDot extends StatelessWidget {
  final bool isSelected;

  const _PaymentRadioDot({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? AppColors.kPrimaryColor
              : (context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.5)),
          width: 2,
        ),
        color: isSelected ? AppColors.kPrimaryColor : Colors.transparent,
      ),
      child: isSelected ? Icon(Icons.check, size: 14.sp, color: AppColors.white) : null,
    );
  }
}

class _BnplBrandLogo extends StatelessWidget {
  final String assetPath;

  const _BnplBrandLogo({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4.r),
      child: Image.asset(
        assetPath,
        height: 26.h,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => SizedBox(width: 40.w, height: 26.h),
      ),
    );
  }
}

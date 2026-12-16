import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_icons.dart';
import '../theme/theme.dart';
import 'box_decoration.dart';

enum CurrencyTypeEnum {
  sar(title: 'ريال سعودي', hint: 'ر.س'),
  yer(title: 'ريال يمني', hint: 'ر.ي'),
  usd(title: 'دولار', hint: 'دولار');

  final String title;
  final String hint;

  const CurrencyTypeEnum({required this.title, required this.hint});
}

class ChooseCurrency extends StatelessWidget {
  const ChooseCurrency({super.key, required this.currencyTypeNotifier});
  final ValueNotifier<CurrencyTypeEnum> currencyTypeNotifier;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: currencyTypeNotifier,
      builder: (context, currencyType, child) {
        return Container(
          height: 50.h,
          decoration: BoxDecoration(
            color: context.customColors?.formColor,
            border: AppBorder.border(context),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButton<CurrencyTypeEnum>(
            value: currencyType,
            hint: Text('اختر العملة', style: context.textTheme.bodyMedium),
            borderRadius: BorderRadius.circular(8.r),
            underline: const SizedBox.shrink(),
            menuWidth: 130.w,
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            dropdownColor: context.customColors?.backgroundTextField,
            icon: const Icon(AppIcons.chevronDown, size: defaultIconSize / 1.5),
            onChanged: (CurrencyTypeEnum? newValue) {
              currencyTypeNotifier.value = newValue!;
            },
            items: CurrencyTypeEnum.values.map<DropdownMenuItem<CurrencyTypeEnum>>((
              CurrencyTypeEnum value,
            ) {
              return DropdownMenuItem<CurrencyTypeEnum>(
                value: value,
                child: Text(
                  value.title,
                  style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

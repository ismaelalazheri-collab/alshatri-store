import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/auth/blocs/user_cubit/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/box_decoration.dart';
import '../../data/models/user_model.dart';

class AccountType extends StatelessWidget {
  const AccountType({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: defaultIconSize.w),
      child: Column(
        children: [
          _buildSelectionAccountType(
            accountType: UserAccountTypes.client,
            title: "حساب عميل",
            description:
                'عند اختيار نوع الحساب كعميل، ستتمكن من تصفح الأدوات والعروض، والتواصل مع مالكي الأدوات عبر الواتساب. و لا يمكنك إضافة أدوات أو عروض.',
          ),
          SizedBox(height: defaultPadding.h),
          // _buildSelectionAccountType(
          //   accountType: UserAccountTypes.manager,
          //   title: "حساب مدير",
          //   description:
          //       'عند اختيار نوع الحساب كمدير، ستتمكن من إضافة أدوات البناء إلى الأقسام المختلفة، وإضافة عروض، وإدارة المحتوى الذي تضيفه.',
          // ),
        ],
      ),
    );
  }

  Widget _buildSelectionAccountType({
    required String title,
    required String description,
    required UserAccountTypes accountType,
  }) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        UserCubit cubit = BlocProvider.of<UserCubit>(context);
        bool isSelected = cubit.accountTypes == accountType;
        cubit.changeAccount(accountType);
        return GestureDetector(
          onTap: () {
            cubit.changeAccount(accountType);
          },
          child: Container(
            height: context.height / 5.8,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: context.isDark ? null : context.themeData.cardColor,
              gradient: context.isDark ? AppLinearGradient.newGradient : null,
              borderRadius: BorderRadius.circular(15.0.r),
              boxShadow: _getBoxShadow(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  textDirection: TextDirection.ltr,
                  children: [
                    Container(
                      height: 26.h,
                      width: 26.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? null : AppColors.grey.withValues(alpha: 0.1),
                        gradient: isSelected ? AppLinearGradient.gradient : null,
                      ),
                      child: isSelected ? Icon(Icons.done, size: 20.w, color: Colors.white) : null,
                    ),
                    Text(title, style: context.textTheme.titleMedium),
                  ],
                ),
                SizedBox(height: 8.h),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: context.locale.isArabic ? 0.w : 10,
                      left: context.locale.isArabic ? 10.w : 0,
                    ),
                    child: Text(description, style: context.textTheme.bodyLarge),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<BoxShadow>? _getBoxShadow(BuildContext context) {
    return <BoxShadow>[
      if (context.isDark)
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          spreadRadius: 0.6,
          blurRadius: 8.0,
          offset: const Offset(0.0, 5.0),
        )
      else
        BoxShadow(
          color: AppColors.grey.withValues(alpha: 0.2),
          spreadRadius: 0.6,
          blurRadius: 8.0,
          offset: const Offset(0.0, 5.0),
        ),
    ];
  }
}

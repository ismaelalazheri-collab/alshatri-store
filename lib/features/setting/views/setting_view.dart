import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/features/setting/widgets/settings_app_bar.dart';
import 'package:building_materials/features/setting/widgets/terms_conditions_widget.dart';
import 'package:building_materials/features/setting/widgets/terms_privacy_policy_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/helpers/helper_user.dart';
import '../../../core/router/routes_constants.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/shared/app_settings_cubit/app_settings_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/is_user_registered.dart';
import '../../../core/widgets/base_app_bar.dart';
import '../../../core/widgets/base_divider.dart';
import '../../../core/widgets/box_decoration.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../auth/data/models/user_model.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/contact_us.dart';
import '../widgets/delete_account_button.dart';
import '../widgets/list_tile_setting.dart';
import '../widgets/logout_button.dart';
import '../widgets/privacy_policy_widget.dart';

class SettingView extends StatelessWidget {
  const SettingView({super.key});
  static double appBarClipperHeight = 150;

  @override
  Widget build(BuildContext context) {
    final isManager = getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager;

    return Scaffold(
      appBar: BaseAppBar(
        size: Size.fromHeight(context.height * (context.isSmallDevice ? 0.4 : 0.34)),
        customAppBar: const SettingsAppBar(),
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -25.h,
            right: 0,
            left: 0,
            bottom: 0,
            child: ListView(
              padding: EdgeInsets.only(
                bottom: context.padding.bottom + defaultPadding.h,
                top: defaultPadding.h,
              ),
              children: [
                Container(
                  margin: EdgeInsets.only(
                    right: defaultPadding.w,
                    left: defaultPadding.w,
                    bottom: 20.h,
                  ),
                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                    color: context.isDark ? null : context.themeData.cardColor,
                    gradient: context.isDark ? AppLinearGradient.newGradient : null,
                    border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
                  ),
                  child: Column(
                    spacing: 20.h,
                    children: [
                      const _AddMoneyButton(),
                      BaseDivider(height: 1.h),
                      _ThemeSwitch(),

                      BaseDivider(height: 1.h),
                      _NotificationSwitch(),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(right: defaultPadding.w, left: defaultPadding.w),
                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                    color: context.isDark ? null : context.themeData.cardColor,
                    gradient: context.isDark ? AppLinearGradient.newGradient : null,
                    border: Border.all(color: AppColors.grey.withValues(alpha: 0.1), width: 1),
                  ),
                  child: Column(
                    children: [
                      const _AboutApp(),
                      BaseDivider(height: defaultPadding.h),
                      const _MyOrdersButton(),

                      if (isManager) ...[
                        BaseDivider(height: defaultPadding.h),
                        _AdminOrdersButton(profileCubit: context.read<ProfileCubit>()),

                        BaseDivider(height: defaultPadding.h),
                        _ManageBestSellersButton(profileCubit: context.read<ProfileCubit>()),
                        BaseDivider(height: defaultPadding.h),
                        _RegisteredUsersButton(profileCubit: context.read<ProfileCubit>()),
                      ],
                      BaseDivider(height: defaultPadding.h),
                      const _PostsButton(),

                      BaseDivider(height: defaultPadding.h),
                      const _TermsButton(),
                      BaseDivider(height: defaultPadding.h),
                      const _PrivacyPolicyButton(),
                      BaseDivider(height: defaultPadding.h),
                      const _AboutUsButton(),
                      BaseDivider(height: defaultPadding.h),
                      const _CompanyInfoButton(),
                      if (isManager) ...[
                        BaseDivider(height: defaultPadding.h),
                        const _OrderManagementButton(),
                      ],
                      BaseDivider(height: defaultPadding.h),
                      const _ShareAppButton(),
                      BaseDivider(height: defaultPadding.h),
                      const _RefundPolicyButton(),
                      BaseDivider(height: defaultPadding.h),
                      const _AboutOwnerButton(),
                      BaseDivider(height: defaultPadding.h),
                      const ContactUs(),
                      BaseDivider(height: defaultPadding.h),
                      const LogoutButton(),
                      BaseDivider(height: defaultPadding.h),
                      DeleteAccountButton(profileCubit: context.read<ProfileCubit>()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(context.isDark ? AppIcons.weatherMoon : AppIcons.weatherSunny),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Text(
            context.isDark ? 'الوضع المعتم' : 'الوضع الفاتح',
            style: context.textTheme.bodyMedium,
          ),
        ),
        const Spacer(),
        CupertinoSwitch(
          value: context.isDark,
          inactiveTrackColor: AppColors.kPrimaryColor200.withValues(alpha: 0.5),
          activeTrackColor: AppColors.kPrimaryColor500,
          onChanged: (newValue) {
            BlocProvider.of<AppSettingsCubit>(
              context,
            ).changeTheme(newValue ? ThemeType.dark : ThemeType.light);
          },
        ),
      ],
    );
  }
}

class _AboutApp extends StatelessWidget {
  const _AboutApp();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.aboutAppView),
      icon: AppIcons.info,
      title: 'عن التطبيق',
    );
  }
}

class _MyOrdersButton extends StatelessWidget {
  const _MyOrdersButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.ordersView),
      icon: AppIcons.document,
      title: 'طلباتي',
    );
  }
}

class _AddMoneyButton extends StatelessWidget {
  const _AddMoneyButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () {
        IsUserRegistered(
          context: context,
          onTap: () {
            // User is logged in, show message that service will be available soon
            CustomToast.showDefaultToast('سيتم توفير هذه الخدمة قريباً');
          },
        );
      },
      icon: AppIcons.addCircle,
      title: 'إضافة أموال',
    );
  }
}

class _AdminOrdersButton extends StatelessWidget {
  final ProfileCubit profileCubit;

  const _AdminOrdersButton({required this.profileCubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      bloc: profileCubit,
      builder: (context, state) {
        if (state is GetProfileSuccessState) {
          final isManager = state.profile.accountType == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        } else {
          // Check from UserHelper as fallback
          final isManager = getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        }

        return ListTileSetting(
          onTap: () => Navigator.pushNamed(context, AppRoutesConstants.adminOrdersView),
          icon: AppIcons.document,
          title: 'إدارة الطلبات',
        );
      },
    );
  }
}

class _ManageBestSellersButton extends StatelessWidget {
  final ProfileCubit profileCubit;

  const _ManageBestSellersButton({required this.profileCubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      bloc: profileCubit,
      builder: (context, state) {
        if (state is GetProfileSuccessState) {
          final isManager = state.profile.accountType == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        } else {
          // Check from UserHelper as fallback
          final isManager = getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        }

        return ListTileSetting(
          onTap: () => Navigator.pushNamed(context, AppRoutesConstants.manageBestSellersView),
          icon: AppIcons.star,
          title: 'إدارة الأكثر مبيعاً',
        );
      },
    );
  }
}

class _RegisteredUsersButton extends StatelessWidget {
  const _RegisteredUsersButton({required this.profileCubit});

  final ProfileCubit profileCubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      bloc: profileCubit,
      builder: (context, state) {
        if (state is GetProfileSuccessState) {
          final isManager = state.profile.accountType == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        } else {
          final isManager = getIt.get<UserHelper>().getAccountType() == UserAccountTypes.manager;
          if (!isManager) return const SizedBox.shrink();
        }

        return ListTileSetting(
          onTap: () => Navigator.pushNamed(context, AppRoutesConstants.registeredUsersView),
          icon: AppIcons.account,
          title: 'المستخدمون',
        );
      },
    );
  }
}

class _PostsButton extends StatelessWidget {
  const _PostsButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.postsView),
      icon: AppIcons.offers,
      title: 'العروض',
    );
  }
}

class _PrivacyPolicyButton extends StatelessWidget {
  const _PrivacyPolicyButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => TermsPrivacyPolicyBottomSheet.show(
        filterContext: context,
        topBarTitle: 'سياسة الخصوصية',
        child: const PrivacyPolicyWidget(),
      ),
      icon: AppIcons.privacy,
      title: 'سياسة الخصوصية',
    );
  }
}

class _TermsButton extends StatelessWidget {
  const _TermsButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => TermsPrivacyPolicyBottomSheet.show(
        filterContext: context,
        topBarTitle: 'شروط الخدمة',
        child: const TermsConditionsWidget(),
      ),
      icon: AppIcons.document,
      title: 'شروط الخدمة',
    );
  }
}

class _AboutUsButton extends StatelessWidget {
  const _AboutUsButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.aboutUsView),
      icon: AppIcons.info,
      title: 'من نحن',
    );
  }
}

class _ShareAppButton extends StatelessWidget {
  const _ShareAppButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.shareAppView),
      icon: AppIcons.share,
      title: 'شارك التطبيق',
    );
  }
}

class _RefundPolicyButton extends StatelessWidget {
  const _RefundPolicyButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.refundPolicyView),
      icon: AppIcons.document,
      title: 'سياسة الإسترجاع',
    );
  }
}

class _AboutOwnerButton extends StatelessWidget {
  const _AboutOwnerButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.aboutOwnerView),
      icon: AppIcons.person,
      title: 'عن المالك',
    );
  }
}

class _CompanyInfoButton extends StatelessWidget {
  const _CompanyInfoButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.companyInfoView),
      icon: AppIcons.documentPdfFill,
      title: 'عن الشركة',
    );
  }
}

class _OrderManagementButton extends StatelessWidget {
  const _OrderManagementButton();

  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      onTap: () => Navigator.pushNamed(context, AppRoutesConstants.orderManagementView),
      icon: AppIcons.sort,
      title: 'إدارة الترتيب',
    );
  }
}

class _NotificationSwitch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        final value = getIt.get<UserHelper>().getNotificationState();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              value == true ? AppIcons.notifications : AppIcons.notificationsOff,
              size: defaultIconSize,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text('الإشعارات', style: context.textTheme.bodyMedium),
            ),
            const Spacer(),
            CupertinoSwitch(
              value: value,
              inactiveTrackColor: AppColors.kPrimaryColor200.withValues(alpha: 0.5),
              activeTrackColor: AppColors.kPrimaryColor500,
              onChanged: (newValue) => setState(() {
                getIt.get<UserHelper>().changeNotificationState(newValue);
              }),
            ),
          ],
        );
      },
    );
  }
}

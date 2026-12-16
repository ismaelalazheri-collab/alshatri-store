import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/box_decoration.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:building_materials/features/setting/cubit/registered_users_cubit.dart';
import 'package:building_materials/features/setting/views/widgets/registered_user_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisteredUsersView extends StatefulWidget {
  const RegisteredUsersView({super.key});

  @override
  State<RegisteredUsersView> createState() => _RegisteredUsersViewState();
}

class _RegisteredUsersViewState extends State<RegisteredUsersView> {
  @override
  void initState() {
    super.initState();
    context.read<RegisteredUsersCubit>().loadRegisteredUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        useCustomBackIconButton: true,
        title: Text(
          'المستخدمون',
          style: context.textTheme.titleLarge?.copyWith(
            color: context.isDark ? null : context.customColors?.primaryColor,
          ),
        ),
        size: const Size.fromHeight(kToolbarHeight),
      ),
      body: BlocBuilder<RegisteredUsersCubit, RegisteredUsersState>(
        builder: (context, state) {
          if (state is RegisteredUsersLoadingState) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (state is RegisteredUsersErrorState) {
            return NotFoundData(error: state.error);
          }
          if (state is RegisteredUsersSuccessState) {
            final users = state.users;
            if (users.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(defaultPadding.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 72.sp, color: AppColors.grey),
                      SizedBox(height: 16.h),
                      Text(
                        'لا يوجد مستخدمون مسجّلون بعد',
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            final signedInCount = users.where((u) => u.accountType != UserAccountTypes.empty).length;
            final managers = users.where((u) => u.accountType == UserAccountTypes.manager).length;
            final clients = users.where((u) => u.accountType == UserAccountTypes.client).length;

            return RefreshIndicator(
              color: AppColors.kPrimaryColor,
              onRefresh: () => context.read<RegisteredUsersCubit>().loadRegisteredUsers(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        defaultPadding.w,
                        defaultPadding.h,
                        defaultPadding.w,
                        8.h,
                      ),
                      child: _StatsHeader(
                        totalAccounts: users.length,
                        signedInCount: signedInCount,
                        managers: managers,
                        clients: clients,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      defaultPadding.w,
                      0,
                      defaultPadding.w,
                      defaultPadding.h + context.padding.bottom,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return RegisteredUserTile(user: users[index]);
                        },
                        childCount: users.length,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({
    required this.totalAccounts,
    required this.signedInCount,
    required this.managers,
    required this.clients,
  });

  final int totalAccounts;
  final int signedInCount;
  final int managers;
  final int clients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppLinearGradient.gradient,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.kPrimaryColor.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.groups_rounded, color: Colors.white.withValues(alpha: 0.95), size: 28.sp),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'إحصائيات الحسابات',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                Text(
                  '$signedInCount',
                  style: TextStyle(
                    fontSize: 42.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.05,
                    fontFamily: defaultFontFamilySemiBold,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  signedInCount == 0
                      ? 'لا يوجد مستخدم أكمل تحديد نوع الحساب بعد'
                      : signedInCount == 1
                          ? 'مستخدم واحد أكمل تسجيل الدخول وتحديد نوع الحساب'
                          : '$signedInCount مستخدمين أكملوا تسجيل الدخول وتحديد نوع الحساب',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'إجمالي السجلات في قاعدة البيانات: $totalAccounts',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _MiniStatCard(
                icon: Icons.admin_panel_settings_outlined,
                label: 'مدراء',
                value: managers,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _MiniStatCard(
                icon: Icons.person_outline_rounded,
                label: 'عملاء',
                value: clients,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Text(
          'قائمة المستخدمين',
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 4.h),
        Text(
          'الأحدث تسجيلاً يظهر أولاً؛ الحسابات بدون تاريخ إنشاء في الأسفل',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: AppBorder.border(context),
        color: context.isDark ? null : context.themeData.cardColor,
        gradient: context.isDark ? AppLinearGradient.newGradient : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 22.sp, color: context.themeData.colorScheme.primary),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.customColors?.blackAndWhite?.withValues(alpha: 0.55),
                  ),
                ),
                Text(
                  '$value',
                  style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

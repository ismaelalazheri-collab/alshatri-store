import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/helpers/helper_user.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/is_user_registered.dart';
import '../../../core/widgets/back_icon_button.dart';
import '../../../core/widgets/delete_or_cancel_buttons.dart';
import '../cubit/profile_cubit.dart';
import 'delete_account_bloc_listener.dart';
import 'delete_account_icon_with_description.dart';
import 'enter_password_to_conform_delete_account.dart';
import 'list_tile_setting.dart';

class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({super.key, required this.profileCubit});
  final ProfileCubit profileCubit;
  @override
  Widget build(BuildContext context) {
    return ListTileSetting(
      isLogoutButton: true,
      icon: AppIcons.deleteAccount,
      title: 'حذف الحساب',
      onTap: () => IsUserRegistered(
        context: context,
        onTap: () => _deleteAccountBottomSheet(context),
      ),
    );
  }

  void _deleteAccountBottomSheet(BuildContext context) {
    WoltModalSheet.show<void>(
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      context: context,
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            id: 'details_account',
            backgroundColor: context.customColors?.bottomSheetColor,
            isTopBarLayerAlwaysVisible: true,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            topBarTitle: Text(
              'حذف الحساب',
              style: modalSheetContext.textTheme.titleLarge,
            ),
            trailingNavBarWidget: CustomBackIconButton(
              icon: Icons.close,
              color: context.themeData.cardColor,
              iconColor: context.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              onPressed: Navigator.of(modalSheetContext).pop,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: Column(
                children: [
                  BlocProvider.value(
                    value: profileCubit,
                    child: const DeleteAccountBlocListener(
                      child: DeleteAccountIconWithDescription(
                        description:
                            'من خلال القيام بذلك، سيتم حذف حسابك نهائيًا\n ولن تتمكن من استرداد حسابك مرة اخرى.\n فهل تريد حذف حسابك؟',
                      ),
                    ),
                  ),
                  DeleteOrCancelButtons(
                    onDelete: () {
                      if (profileCubit.isSignInUsingGoogle) {
                        profileCubit.deleteMyAccount(
                          password: '',
                          userType: getIt.get<UserHelper>().getAccountType(),
                        );
                      } else {
                        WoltModalSheet.of(modalSheetContext).showNext();
                      }
                    },
                  )
                ],
              ),
            ),
          ),
          WoltModalSheetPage(
            id: 'conform_delete_account',
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: context.customColors?.bottomSheetColor,
            isTopBarLayerAlwaysVisible: true,
            topBarTitle: Text(
              'حذف الحساب',
              style: modalSheetContext.textTheme.titleLarge,
            ),
            trailingNavBarWidget: CustomBackIconButton(
              icon: Icons.close,
              iconColor: context.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              color: context.themeData.cardColor,
              onPressed: Navigator.of(modalSheetContext).pop,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: Column(
                children: [
                  const DeleteAccountIconWithDescription(
                    description:
                        'أدخل كلمة المرور لتأكيد حذف حسابك ،\nتأكد من هذا الاجراء لأنه سيتم حذف جميع\n البيانات ولا يمكن إستعادتها مرة اخرى',
                  ),
                  BlocProvider.value(
                    value: profileCubit,
                    child: const EnterPasswordToConformDeleteAccount(),
                  ),
                ],
              ),
            ),
          ),
        ];
      },
    );
  }
}

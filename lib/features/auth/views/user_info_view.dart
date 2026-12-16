import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/image/select_image_cubit/select_image_cubit.dart';
import 'package:building_materials/core/widgets/custom_button.dart';
import 'package:building_materials/features/auth/widgets/user_info/user_info_view_bloc_listener.dart';
import 'package:building_materials/features/auth/widgets/user_info/user_info_view_model.dart';
import 'package:building_materials/features/auth/widgets/user_info/username_form.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/services/services_locator.dart';
import '../blocs/user_cubit/user_cubit.dart';
import '../data/models/user_model.dart';
import '../widgets/user_info/account_type.dart';
import '../widgets/user_info/add_profile_image.dart';
import '../widgets/user_info/phone_number/phone_number_form.dart';
import '../widgets/user_info/user_info_app_bar.dart';
import '../widgets/user_info/user_info_item.dart';

class UserInfoView extends StatefulWidget {
  const UserInfoView({super.key});

  @override
  State<UserInfoView> createState() => _UserInfoViewState();
}

class _UserInfoViewState extends State<UserInfoView> {
  late final UserInfoViewModel _viewModel;
  late final UserCubit _userInfoCubit;

  @override
  void initState() {
    super.initState();
    _userInfoCubit = BlocProvider.of<UserCubit>(context);
    _userInfoCubit.scrollController = ScrollController();
    _viewModel = UserInfoViewModel(_userInfoCubit);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UserInfoAppBar(
        userInfoCubit: _userInfoCubit,
        lengthItems: _buildPages().length,
      ),
      body: SafeArea(
        child: BlocBuilder<UserCubit, UserState>(
          buildWhen: (previous, current) => current is NextPageState,
          builder: (context, state) {
            return Column(
              children: [
                Expanded(child: _buildPageView(_buildPages())),
                _buildActionButton(),
                SizedBox(height: (context.padding.bottom + 15).h),
              ],
            );
          },
        ),
      ),
    );
  }

  List<UserInfoItemModel> _buildPages() {
    return [
      _createPhoneNumberPage(),
      _createPage(
        const AccountType(),
        "أختر نوع الحساب",
        "سيساعد ذلك في تمكينك من الحصول علي \nالمتطلبات التي تناسب إهتماماتك.",
      ),
      _createPage(
        BlocProvider(
          create: (context) => SelectImageCubit(),
          child: const AddProfileImage(),
        ),
        'صورة ملفك الشخصي',
        'سيساعد ذلك من زيادة الشفافية في التعامل \nبين العميل والمالك.',
      ),
      if (_userInfoCubit.isSignInUsingApple) _createUsernamePage(),
    ];
  }

  UserInfoItemModel _createPage(Widget child, String title, String description) {
    return UserInfoItemModel(
      child: child,
      title: title,
      description: description,
    );
  }

  UserInfoItemModel _createUsernamePage() {
    return UserInfoItemModel(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
        child: UsernameForm(
          usernameController: _viewModel.usernameController,
        ),
      ),
      title: 'اسم المستخدم',
      description: "يرجى إدخال اسم المستخدم الخاص بك.\nسيتم استخدامه في جميع أنحاء التطبيق.",
    );
  }

  UserInfoItemModel _createPhoneNumberPage() {
    return UserInfoItemModel(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding.w),
        child: PhoneNumberForm(
          phoneFormKey: _viewModel.phoneFormKey,
          phoneController: _viewModel.phoneController,
          countryCodeController: _viewModel.countryCodeController,
        ),
      ),
      title: 'رقم الهاتف',
      description: _userInfoCubit.accountTypes == UserAccountTypes.client
          ? 'يساعدنا معرفة رقم هاتفك في توثيق \nملكية الحساب.'
          : "أدخل رقم هاتفك المُستخدم في واتساب لتمكين\n العملاء من التواصل معك للاستفسار \nعن المنتجات التي تعرضها.",
    );
  }

  Widget _buildPageView(List<UserInfoItemModel> pages) {
    return PageView.builder(
      itemCount: pages.length,
      physics: const NeverScrollableScrollPhysics(),
      controller: _viewModel.pageController,
      onPageChanged: (value) {
        if (value > 0) _userInfoCubit.changeIndex(value, context);
      },
      itemBuilder: (context, index) {
        return UserInfoItem(parameters: pages[index]);
      },
    );
  }

  Widget _buildActionButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: defaultIconSize.w),
      child: UserInfoViewBlocListener(
        onSuccessSaveUserInfo: () => _viewModel.onSuccessSaveUserInfo(context),
        childWidget: CustomButton(
          onPressed: () => _handleButtonPress(),
          label: 'مُتابعه',
        ),
      ),
    );
  }

  void _handleButtonPress() async {
    switch (_userInfoCubit.currentIndex) {
      case 0:
        _viewModel.validatePhoneThenSendOTP(context);
        break;
      case 1:
        _userInfoCubit.nextStep(_viewModel.pageController);
      case 2:
        if (_userInfoCubit.isSignInUsingApple) {
          _userInfoCubit.nextStep(_viewModel.pageController);
        } else {
          _viewModel.saveUserInfo(context);
        }
      case 3:
        await _validateUsernameThenSaveUser();

        break;
    }
  }

  Future<void> _validateUsernameThenSaveUser() async {
    if (_viewModel.usernameIsValid()) {
      final helper = getIt.get<UserHelper>();

      await helper.saveUsername(_viewModel.usernameController.text);
      if (mounted) {
        _viewModel.saveUserInfo(context);
      }
    }
  }
}

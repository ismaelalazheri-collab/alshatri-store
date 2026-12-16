import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/auth/blocs/user_cubit/user_cubit.dart';

import '../../../../core/router/routes_constants.dart';
import '../../data/models/user_model.dart';

class UserInfoViewModel {
  final UserCubit _userInfoCubit;
  final PageController _pageController = PageController(initialPage: 0);
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController countryCodeController = TextEditingController();
  final GlobalKey<FormState> _phoneFormKey = GlobalKey<FormState>();
  TextEditingController usernameController = TextEditingController();

  String pinCodeValue = '';
  UserInfoViewModel(this._userInfoCubit);
  PageController get pageController => _pageController;
  GlobalKey<FormState> get phoneFormKey => _phoneFormKey;

  void dispose() {
    _pageController.dispose();
    phoneController.dispose();
    countryCodeController.dispose();
    usernameController.dispose();
    _userInfoCubit.scrollController.dispose();
  }

  void validatePhoneThenSendOTP(BuildContext context) {
    if (_phoneFormKey.currentState!.validate() && !phoneController.text.isEmptyOrNull) {
      _userInfoCubit.nextStep(pageController);
    } else if (phoneController.text.isEmptyOrNull) {
      CustomToast.showErrorToast('رقم الهاتف لا يمكن أن يكون فارغًا');
    }
  }

  bool usernameIsValid() {
    if (!usernameController.text.isEmptyOrNull && usernameController.text.length >= 3) {
      return true;
    } else if (usernameController.text.isEmptyOrNull) {
      CustomToast.showErrorToast('اسم المستخدم لا يمكن أن يكون فارغًا');

      return false;
    } else if (usernameController.text.length < 3) {
      CustomToast.showErrorToast('اسم المستخدم يجب أن يكون 3 أحرف على الأقل');
      return false;
    }

    return false;
  }

  void onSuccessSaveUserInfo(BuildContext context) {
    getIt.get<UserHelper>().saveUserLoggedIn(true);
    getIt.get<UserHelper>().saveAccountType(_userInfoCubit.accountTypes);

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutesConstants.navigationBarView,
      (route) => false,
    );
  }

  void saveUserInfo(BuildContext context) async {
    final userID = getIt.get<FirebaseAuth>().currentUser?.uid;
    final helper = getIt.get<UserHelper>();
    _userInfoCubit.saveUserInfo(
      userID: userID.validate(),
      userInfo: UserModel(
        email: helper.getEmail(),
        name: helper.getUsername(),
        phoneNumber: getPhoneNumber,
        accountType: _userInfoCubit.accountTypes,
        profileImage: _userInfoCubit.imageFile?.path ?? '',
      ).toMap(),
    );
  }

  String? get getPhoneNumber {
    if (phoneController.text.isEmptyOrNull) return null;
    return "${countryCodeController.text}-${phoneController.text}";
  }

  String get getPhoneNumberStyle {
    if (phoneController.text.isEmptyOrNull) return 'no found phone';
    String countryCode = countryCodeController.text;
    String phone = phoneController.text;
    return '$countryCode-${phone.formatNumberWithSlash()}';
  }
}

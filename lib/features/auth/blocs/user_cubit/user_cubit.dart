import 'dart:io' as io;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../../core/helpers/helper_user.dart';
import '../../../../core/networking/type_response.dart';
import '../../../../core/services/services_locator.dart';
import '../../../../core/widgets/custom_toast.dart';
import '../../data/models/user_model.dart';
import '../../data/user_repository.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit({required this.userRepository}) : super(UserInitial());
  final BaseUserRepository userRepository;
  int currentIndex = 0;
  UserAccountTypes accountTypes = UserAccountTypes.empty;
  double widthLineProgressIndicator = 0;
  late ScrollController scrollController;
  int lengthPages = 0;
  io.File? imageFile;

  void saveUserInfo({
    required Map<String, dynamic> userInfo,
    required String userID,
  }) async {
    emit(LoadingSaveUserInfo());

    final saveUserInfo = await userRepository.saveUserInfo(
      userInfo: userInfo,
      userID: userID,
      imageFile: imageFile,
    );

    if (saveUserInfo is Success) {
      if (!saveUserInfo.success.isEmptyOrNull) {
        getIt.get<UserHelper>().saveImageUri(saveUserInfo.success!);
      }
      emit(SuccessSaveUserInfo());
    } else {
      emit(ErrorSaveUserInfo(saveUserInfo.failure.validate()));
    }
  }

  void changeAccount(UserAccountTypes type) {
    accountTypes = type;
    emit(ChangeAccountTypeState());
  }

  void nextStep(PageController pageController) {
    if (shouldChangePage()) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  bool shouldChangePage() {
    if (accountTypes == UserAccountTypes.empty && currentIndex == 1) {
      CustomToast.showErrorToast("الرجاء اختيار نوع الحساب");
      return false;
    } else if (imageFile == null && currentIndex == 2) {
      CustomToast.showErrorToast('الرجاء إضافة الصورة الخاصة بك');
      return false;
    }

    return true;
  }

  void changeIndex(int index, BuildContext context) {
    currentIndex = index;
    emit(NextPageState());
  }

  void skip(PageController pageController) {
    currentIndex = 1;
    pageController.animateToPage(
      currentIndex,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void scrollLisToUpForShowPinFormField(BuildContext context) {
    Future.delayed(const Duration(milliseconds: 100), () {
      scrollController.animateTo(
        300.h,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
      );
    });
  }

  bool get isSignInUsingApple {
    final currentUser = getIt.get<FirebaseAuth>().currentUser;
    final isSignInWithApple =
        currentUser?.providerData.any((data) => data.providerId == 'apple.com') ?? false;
    return isSignInWithApple;
  }
}

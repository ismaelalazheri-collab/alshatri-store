import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/error_messages_constants.dart';
import '../../../../core/helpers/helper_user.dart';
import '../../../../core/networking/handel_firebase_errors.dart';
import '../../../../core/networking/type_response.dart';
import '../../../../core/services/notifications/fcm_offers_topic_service.dart';
import '../../../../core/services/services_locator.dart';
import '../../../../core/shared/validate.dart';
import '../../../../core/utils/enums.dart';
import '../../../../core/widgets/custom_toast.dart';
import '../../data/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/user_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.authRepository, required this.userRepository}) : super(AuthInitial());

  final BaseAuthRepository authRepository;
  final BaseUserRepository userRepository;
  static AuthCubit get(BuildContext context) => BlocProvider.of(context);

  late TextEditingController emailController;
  late TextEditingController usernameController;
  late TextEditingController passwordController;

  final UserHelper _helper = getIt.get<UserHelper>();

  void _signInWithEmailAndPassword() async {
    try {
      emit(SignInLoading());

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final userCredential = await authRepository.signIn(
        email: email,
        password: password,
      );

      if (userCredential is Failure) {
        emit(SignInError(userCredential.failure.validate()));
        return;
      }

      final getUser = await userRepository.getUser(userCredential.success!.user!.uid);

      if (getUser is Failure) {
        if (getUser.failure == AuthFailuresEnum.userNotSignIn) {
          emit(NavigateToUserInfo(user: userCredential.success!.user!));
        } else {
          emit(SignInError(getUser.failure?.message.validate() ?? ErrorMessages.unknownError));
        }
      } else {
        if (!_hasAccountType(getUser.success?.data())) {
          emit(NavigateToUserInfo(user: userCredential.success!.user!));
          return;
        }
        await cachedUserInfo(
          name: getUser.success?.get('name'),
          email: getUser.success?.get('email'),
          typeAccount: UserAccountTypes.values.byName(getUser.success!.get('accountType')),
          // image:
          //       _hasAccountType(getUser.success?.data())
          // ? getUser.success?.data() != null?['profileImage']
          // : null
          // _hasAccountType(getUser.success?.data())
          //     ? getUser.success?.get('profileImage') ?? ''
          //     : null,
        );

        emit(SignInSuccess());
      }
    } on Exception catch (e) {
      emit(SignInError(e.toString()));
    }
  }

  bool _hasAccountType(Map<String, dynamic>? data) => data?.containsKey('accountType') == true;

  void _signUpWithEmailAndPassword() async {
    try {
      emit(SignUpLoading());

      final userCredential = await authRepository.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (userCredential is Failure) {
        emit(SignUpError(userCredential.failure.validate()));
        return;
      }

      final saveUser = await userRepository.saveEmailAndUsername(
        email: emailController.text.trim(),
        name: usernameController.text.trim(),
        userId: userCredential.success?.user?.uid ?? '',
      );
      if (saveUser is Failure) {
        emit(SignUpError(saveUser.failure.validate()));
        return;
      } else if (saveUser is Success) {
        await cachedUserInfo(
          name: usernameController.text.trim(),
          email: emailController.text.trim(),
        );

        emit(SignUpSuccess());
      }
    } on Exception catch (e) {
      emit(SignUpError(e.toString()));
    }
  }

  void signInWithGoogle() async {
    try {
      emit(RegisterWithGoogleOrAppleLoading());

      final googleAuth = await authRepository.googleSignIn();

      if (googleAuth is Failure) {
        emit(RegisterWithGoogleOrAppleError(googleAuth.failure.validate()));
        return;
      } else if (googleAuth is Success) {
        final isUserExisted = await userRepository.isUserAlreadySignIn(
          googleAuth.success!.user!.uid,
        );
        if (isUserExisted is Failure) {
          if (isUserExisted.failure == AuthFailuresEnum.userNotSignIn) {
            await _saveUserWithUserNotExisted(googleAuth);
          } else {
            emit(RegisterWithGoogleOrAppleError(isUserExisted.failure?.message.validate() ?? ''));
          }
        } else if (isUserExisted is Success) {
          await cachedUserInfo(
            typeAccount: isUserExisted.success!.accountType,
            email: isUserExisted.success!.email.validate(),
            image: isUserExisted.success!.profileImage.validate(),
            name: isUserExisted.success!.name.validate(),
          );

          getIt.get<UserHelper>().saveUserLoggedIn(true);
          getIt.get<UserHelper>().saveAccountType(isUserExisted.success!.accountType);

          emit(NavigateToNavigatorBar());
        }
      }
    } on FirebaseAuthException catch (e) {
      emit(RegisterWithGoogleOrAppleError(FirebaseErrorHandler.filterError(e)));
    } on Exception catch (e) {
      emit(RegisterWithGoogleOrAppleError(e.toString()));
    }
  }

  Future<void> _saveUserWithUserNotExisted(Response<String, UserCredential> userData) async {
    final saveUser = await userRepository.saveEmailAndUsername(
      email: userData.success?.user?.email ?? '',
      name: userData.success?.user?.displayName ?? '',
      userId: userData.success?.user?.uid ?? '',
    );
    if (saveUser is Failure) {
      emit(RegisterWithGoogleOrAppleError(saveUser.failure.validate()));
    } else if (saveUser is Success) {
      emit(NavigateToUserInfo(user: userData.success!.user!));
    }
  }

  Future<void> cachedUserInfo({
    String? name,
    String? image,
    String? email,
    UserAccountTypes? typeAccount,
  }) async {
    if (name != null) await _helper.saveUsername(name);
    if (email != null) await _helper.saveEmail(email);
    if (image != null) await _helper.saveImageUri(image);
    if (typeAccount != null) {
      await getIt.get<UserHelper>().saveAccountType(typeAccount);
    }
  }

  void signInWithAppleAccount() async {
    try {
      emit(RegisterWithGoogleOrAppleLoading());

      final googleAuth = await authRepository.appleSignIn();

      if (googleAuth is Failure) {
        emit(RegisterWithGoogleOrAppleError(googleAuth.failure.validate()));
        return;
      } else if (googleAuth is Success) {
        final isUserExisted = await userRepository.isUserAlreadySignIn(
          googleAuth.success!.user!.uid,
        );

        if (isUserExisted is Failure) {
          if (isUserExisted.failure == AuthFailuresEnum.userNotSignIn) {
            await _saveUserWithUserNotExisted(googleAuth);
          } else {
            emit(RegisterWithGoogleOrAppleError(isUserExisted.failure?.message.validate() ?? ''));
          }
        } else if (isUserExisted is Success) {
          await cachedUserInfo(
            typeAccount: isUserExisted.success!.accountType,
            email: isUserExisted.success!.email.validate(),
            image: isUserExisted.success!.profileImage.validate(),
            name: isUserExisted.success!.name.validate(),
          );

          getIt.get<UserHelper>().saveUserLoggedIn(true);
          getIt.get<UserHelper>().saveAccountType(isUserExisted.success!.accountType);

          emit(NavigateToNavigatorBar());
        }
      }
    } on FirebaseAuthException catch (e) {
      emit(RegisterWithGoogleOrAppleError(FirebaseErrorHandler.filterError(e)));
    } on Exception catch (e) {
      emit(RegisterWithGoogleOrAppleError(e.toString()));
    }
  }

  void _resetPassword() async {
    emit(ResetPasswordLoading());
    final reset = await authRepository.resetPassword(emailController.text.trim());

    if (reset is Failure) {
      emit(ResetPasswordError(reset.failure.validate()));
    } else {
      emit(ResetPasswordSuccess());
    }
  }

  void signOut() async {
    emit(LoadingSignOutState());
    final signOut = await authRepository.signOut();
    if (signOut is Success) {
      await getIt<FcmOffersTopicService>().unsubscribeFromOffersTopic();
      emit(SuccessSignOutState());
    } else {
      emit(ErrorSignOutState(signOut.failure.validate()));
    }
  }

  bool get validateEmail {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      CustomToast.showErrorToast('البريد الإلكتروني لا يمكن أن يكون فارغًا');
      return false;
    }
    if (!InputValidation().isValidEmail(email)) {
      CustomToast.showErrorToast('البريد الإلكتروني غير صالح');
      return false;
    }
    if (email.length < 6) {
      CustomToast.showErrorToast('يجب أن يحتوي البريد الإلكتروني على ٦ أحرف على الأقل');
      return false;
    }
    return true;
  }

  bool get validateUsername {
    final name = usernameController.text.trim();
    if (name.isEmpty) {
      CustomToast.showErrorToast('اسم المستخدم لا يمكن أن يكون فارغًا');
      return false;
    }
    if (name.length < 2) {
      CustomToast.showErrorToast('يجب أن يحتوي اسم المستخدم على حرفين على الأقل');
      return false;
    }
    return true;
  }

  bool get validatePassword {
    final pass = passwordController.text.trim();
    if (pass.isEmpty) {
      CustomToast.showErrorToast('كلمة المرور لا يمكن أن تكون فارغة');
      return false;
    }
    if (pass.length < 4) {
      CustomToast.showErrorToast('يجب أن تحتوي كلمة المرور على ٤ أحرف على الأقل');
      return false;
    }
    return true;
  }

  void validateThenSignIn() {
    if (validateEmail && validatePassword) _signInWithEmailAndPassword();
  }

  void validateThenSignUp() {
    if (validateEmail && validatePassword && validateUsername) _signUpWithEmailAndPassword();
  }

  void validateThenDoSendEmail() {
    if (validateEmail) _resetPassword();
  }

  void initController() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    usernameController = TextEditingController();
  }

  void disposeController() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
  }
}

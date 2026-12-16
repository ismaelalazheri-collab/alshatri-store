import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/extensions/string_extension.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/services/services_locator.dart';
import '../../auth/data/models/user_model.dart';
import '../data/profile_model.dart';
import '../data/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this.profileRepository, required this.auth, required this.userHelper})
    : super(ProfileInitial());
  final BaseProfileRepository profileRepository;
  final FirebaseAuth auth;
  ProfileModel? profile;
  final UserHelper userHelper;

  void getProfile() async {
    emit(GetProfileLoadingState());

    if (auth.currentUser == null ||
        auth.currentUser?.isAnonymous == true ||
        getIt.get<UserHelper>().isUserLoggedIn() == false) {
      emit(
        GetProfileSuccessState(
          profile: ProfileModel(
            name: 'حساب تجريبي',
            email: 'Anonymous@building_materials.com',
            phoneNumber: '+967-773228315',
            profileImage: ImagesConstants.profile,
            accountType: UserAccountTypes.empty,
          ),
        ),
      );

      return;
    }
    final response = await profileRepository.getProfile(auth.currentUser!.uid);

    if (response is Success) {
      profile = response.success;
      emit(GetProfileSuccessState(profile: response.success!));
    } else {
      emit(GetProfileErrorState(error: response.failure.validate()));
    }
  }

  void updateProfile({required ProfileModel profile, required String? oldImageUri}) async {
    emit(UpdateProfileLoadingState());

    final response = await profileRepository.updateProfile(
      oldImageUri: oldImageUri,
      profile: profile,
    );
    if (response is Success) {
      if (!isClosed) {
        emit(UpdateProfileSuccessState());
      }
      if (response.success?.profileImage.isEmptyOrNull == false) {
        await userHelper.saveImageUri(response.success!.profileImage!);
      }
      await Future.wait([
        userHelper.saveEmail(response.success!.email),
        userHelper.saveUsername(response.success!.name),
      ]);
    } else if (response is Failure && !isClosed) {
      emit(UpdateProfileErrorState(error: response.failure.toString()));
    }
  }

  void deleteMyAccount({required String password, required UserAccountTypes userType}) async {
    emit(DeleteAccountLoadingState());
    final response = await profileRepository.deleteAccount(
      userType: userType,
      password: password,
      profileImage: profile?.profileImage ?? '',
    );
    if (response is Success) {
      if (!isClosed) {
        emit(DeleteAccountSuccessState());
      }
    } else if (response is Failure) {
      if (!isClosed) {
        emit(DeleteAccountErrorState(error: response.failure.toString()));
      }
    }
  }

  void refreshProfileView() => emit(RefreshProfileState());

  bool get isSignInUsingGoogle {
    final currentUser = getIt.get<FirebaseAuth>().currentUser;

    final isSignInWithGoogle =
        currentUser?.providerData.any((data) => data.providerId == 'google.com') ?? false;
    final isSignInWithApple =
        currentUser?.providerData.any((data) => data.providerId == 'apple.com') ?? false;

    return (isSignInWithGoogle || isSignInWithApple) ? true : false;
  }
}

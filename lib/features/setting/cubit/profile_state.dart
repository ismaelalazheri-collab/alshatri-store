part of 'profile_cubit.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {}

final class GetProfileLoadingState extends ProfileState {}

final class GetProfileSuccessState extends ProfileState {
  final ProfileModel profile;

  GetProfileSuccessState({required this.profile});
}

final class GetProfileErrorState extends ProfileState {
  final String error;

  GetProfileErrorState({required this.error});
}

// Update Profile States
class UpdateProfileLoadingState extends ProfileState {}

class UpdateProfileSuccessState extends ProfileState {}

class UpdateProfileErrorState extends ProfileState {
  const UpdateProfileErrorState({required this.error});

  final String error;
}

// Delete Account States
class DeleteAccountLoadingState extends ProfileState {}

class DeleteAccountSuccessState extends ProfileState {}

class DeleteAccountErrorState extends ProfileState {
  const DeleteAccountErrorState({required this.error});

  final String error;
}



// Refresh Profile
class RefreshProfileState extends ProfileState {}

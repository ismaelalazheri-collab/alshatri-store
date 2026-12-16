part of 'registered_users_cubit.dart';

abstract class RegisteredUsersState {}

class RegisteredUsersInitial extends RegisteredUsersState {}

class RegisteredUsersLoadingState extends RegisteredUsersState {}

class RegisteredUsersSuccessState extends RegisteredUsersState {
  RegisteredUsersSuccessState({required this.users});

  final List<UserModel> users;
}

class RegisteredUsersErrorState extends RegisteredUsersState {
  RegisteredUsersErrorState({required this.error});

  final String error;
}

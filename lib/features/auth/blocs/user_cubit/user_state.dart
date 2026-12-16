part of 'user_cubit.dart';

sealed class UserState {}

final class UserInitial extends UserState {}

final class NextPageState extends UserState {}


// Save User Information
final class LoadingSaveUserInfo extends UserState {}

final class SuccessSaveUserInfo extends UserState {}

final class ErrorSaveUserInfo extends UserState {
  final String error;

  ErrorSaveUserInfo(this.error);
}


final class ChangeAccountTypeState extends UserState {}

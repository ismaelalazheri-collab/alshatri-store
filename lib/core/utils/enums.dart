import '../constants/error_messages_constants.dart';

enum AuthFailuresEnum {
  userNotSignIn(message: 'user not signIn'),
  noInternet(message: ErrorMessages.noInternetError),
  catchError(message: ErrorMessages.unknownError),
  firebaseError(message: ErrorMessages.unknownError);

  final String? message;

  const AuthFailuresEnum({this.message});
}

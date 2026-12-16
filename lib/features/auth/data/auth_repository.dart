import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/helpers/helper_shared_preferences.dart';
import '../../../core/networking/handel_firebase_errors.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';

abstract class BaseAuthRepository {
  Future<Response<String, UserCredential>> signIn(
      {required String email, required String password});

  Future<Response<String, UserCredential>> signUp(
      {required String email, required String password});

  Future<Response<String, UserCredential>> googleSignIn();

  Future<Response<String, UserCredential>> appleSignIn();
  Future<Response<String, bool>> resetPassword(String email);
  Future<Response<String, bool>> signOut();
}

class AuthRepositoryImpl extends BaseAuthRepository {
  final FirebaseAuth firebaseAuth;
  final NetworkInfo networkInfo;
  final FirebaseFirestore fireStore;

  AuthRepositoryImpl(
      {required this.firebaseAuth, required this.networkInfo, required this.fireStore});

  @override
  Future<Response<String, UserCredential>> signIn(
      {required String email, required String password}) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      UserCredential userCredential =
          await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);

      return Success(userCredential);
    } on FirebaseAuthException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, UserCredential>> signUp(
      {required String email, required String password}) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      UserCredential userCredential =
          await firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);

      return Success(userCredential);
    } on FirebaseAuthException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, UserCredential>> googleSignIn() async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return Failure('Unknown error GoogleSignIn, please retry again.');

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);

      final user = await firebaseAuth.signInWithCredential(credential);
      final providers = user.user?.providerData.map((p) => p.providerId).toList();
      if (providers?.contains('apple.com') == true) {
        await user.user?.unlink(providers![providers.indexOf('google.com')]);
        return Failure(ErrorMessages.emailAlreadyExisted);
      }
      if (user.user == null) return Failure('Unknown error GoogleSignIn, please retry again.');
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, UserCredential>> appleSignIn() async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      final oAuthCredential = OAuthProvider('apple.com').credential(
        accessToken: appleCredential.authorizationCode,
        idToken: appleCredential.identityToken,
      );
      final userCredential = await firebaseAuth.signInWithCredential(oAuthCredential);
      final providers = userCredential.user?.providerData.map((p) => p.providerId).toList();
      if (providers?.contains('google.com') == true) {
        await userCredential.user?.unlink(providers![providers.indexOf('apple.com')]);
        return Failure(ErrorMessages.emailAlreadyExisted);
      }

      if (userCredential.user == null) {
        return Failure("Unknown error FirebaseAuth, please retry again.");
      }

      return Success(userCredential);
    } on FirebaseAuthException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, bool>> resetPassword(String email) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return Success(true);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, bool>> signOut() async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await Future.wait([firebaseAuth.signOut(), HelperSharedPreferences.clear()]);
      return Success(true);
    } on FirebaseAuthException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }
}

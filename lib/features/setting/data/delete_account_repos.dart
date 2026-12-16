import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';

import '../../../core/helpers/helper_shared_preferences.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/handel_firebase_errors.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/services/services_locator.dart';
import '../../chat/data/chat_repository.dart';

class DeleteAccountRepos {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  final GoogleSignIn googleSignIn;
  final FirebaseAuth auth;

  DeleteAccountRepos({
    required this.fireStore,
    required this.networkInfo,
    required this.googleSignIn,
    required this.auth,
  });

  static const String _profileCollection = FirebaseCollections.users;
  static const String _postCollection = FirebaseCollections.posts;
  static const String _toolCollection = FirebaseCollections.buildingTools;
  static final currentUser = getIt.get<FirebaseAuth>().currentUser;

  Future<Response<String, bool>> deleteAccount({
    String? password,
    String? profileImage,
    required UserAccountTypes userType,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      if (currentUser != null) {
        await reauthenticate(currentUser!, password);

        if (userType == UserAccountTypes.manager) {
          await Future.wait([_deletePosts(currentUser!.uid), _deleteTools(currentUser!.uid)]);
        }

        await getIt<ChatRepository>().deleteAllChatsForUser(currentUser!.uid);

        await _deleteUserProfile(profileImage, currentUser!);

        await HelperSharedPreferences.clear();
        return Success(true);
      } else {
        return Failure('user not found');
      }
    } catch (error) {
      return Failure(FirebaseErrorHandler.filterError(error));
    }
  }

  Future<void> reauthenticate(User user, String? password) async {
    if (isSignInWithApple) {
      await reauthenticateWithApple();
    } else if (isSignInWithGoogle) {
      await reauthenticateWithGoogle();
    } else {
      if (password == null) throw "Password required for email authentication";
      await _reauthenticateWithCredential(user, password);
    }
  }

  Future<void> _deletePosts(String userId) async {
    final posts =
        await fireStore.collection(_postCollection).where('userId', isEqualTo: userId).get();

    final batch = fireStore.batch();
    final errors = <String>[];

    for (var doc in posts.docs) {
      try {
        batch.delete(doc.reference);
        final imageUrl = doc.get('imageUrl');
        if (imageUrl != null) {
          final deleteFile = await FileService().deleteFile(imageUrl);
          if (deleteFile is Failure) errors.add('Failed to delete image $imageUrl');
        }
      } catch (e) {
        errors.add('Failed to process post ${doc.id}: $e');
      }
    }

    await batch.commit();
    if (errors.isNotEmpty) throw errors.join('\n');
  }

  Future<void> _deleteTools(String userId) async {
    final tools =
        await fireStore.collection(_toolCollection).where('ownerId', isEqualTo: userId).get();

    final batch = fireStore.batch();
    for (var doc in tools.docs) {
      batch.delete(doc.reference);
      final deleteFile = await FileService().deleteFile(doc.get('image'));
      if (deleteFile is Failure) throw deleteFile.failure.validate();
    }
    await batch.commit();
  }

  Future<void> _reauthenticateWithCredential(User user, String password) async {
    String email = user.email!;
    final credential = EmailAuthProvider.credential(email: email.trim(), password: password);
    await user.reauthenticateWithCredential(credential);
  }

  Future<void> _deleteUserProfile(String? profileImage, User user) async {
    try {
      if (!profileImage.isEmptyOrNull) {
        final deleteResult = await FileService().deleteFile(profileImage!);
        if (deleteResult is Failure) {
          // Log the error but continue with account deletion
          debugPrint('Failed to delete profile image: ${deleteResult.failure}');
        }
      }
      await fireStore.collection(_profileCollection).doc(user.uid).delete();
      await user.delete();
    } catch (e) {
      // Ensure user.delete() is attempted even if other operations fail
      await user.delete().catchError((_) {});
      rethrow;
    }
  }

  Future<void> reauthenticateWithGoogle() async {
    User? user = auth.currentUser;

    if (user == null) {
      throw "User is not signed in."; // User should be signed in to delete account
    }

    // Initiate Google Sign-In to get fresh credentials
    GoogleSignInAccount? googleUser =
        await googleSignIn.signInSilently(); // Use signInSilently to avoid prompting for login
    if (googleUser == null) throw "something is wrong, please try again";

    GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await user.reauthenticateWithCredential(credential);
  }

  Future<void> reauthenticateWithApple() async {
    final appleProvider = AppleAuthProvider();
    final user = auth.currentUser;
    if (user == null) throw "User not signed in";

    await user.reauthenticateWithProvider(appleProvider);
  }

  bool get isSignInUsingGoogleOrApple {
    return (isSignInWithGoogle || isSignInWithApple) ? true : false;
  }

  bool get isSignInWithApple {
    return currentUser?.providerData.any((data) => data.providerId == 'apple.com') ?? false;
  }

  bool get isSignInWithGoogle {
    return currentUser?.providerData.any((data) => data.providerId == 'google.com') ?? false;
  }
}

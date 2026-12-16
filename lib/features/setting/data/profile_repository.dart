import 'dart:io';

import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/error_messages_constants.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/handel_firebase_errors.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../auth/data/models/user_model.dart';
import 'delete_account_repos.dart';
import 'profile_model.dart';

abstract class BaseProfileRepository {
  Future<Response<String, ProfileModel>> getProfile(String userId);

  Future<Response<String, ProfileModel>> updateProfile({
    required ProfileModel profile,
    required String? oldImageUri,
  });

  Future<Response<String, bool>> deleteAccount({
    required String password,
    required String? profileImage,
    required UserAccountTypes userType,
  });
  // Update all posts related by owner if update user name or image profile
  Future<Response<String, bool>> updateAllPostsWhenOwnerUpdateProfile({
    required String userId,
    required String profileImage,
    required String username,
  });
}

class ProfileRepositoryImpl extends BaseProfileRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  final GoogleSignIn googleSignIn;
  final FirebaseAuth auth;
  ProfileRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
    required this.googleSignIn,
    required this.auth,
  });

  static const String _profileCollection = FirebaseCollections.users;
  static const String _postCollection = FirebaseCollections.posts;
  static const String _servicesCollection = FirebaseCollections.services;

  @override
  Future<Response<String, ProfileModel>> getProfile(String userId) async {
    try {
      final query = fireStore.collection(_profileCollection).doc(userId);
      final profile = await query.get();
      if (profile.exists) {
        return Success(ProfileModel.fromMap(profile.data()!, profile.id));
      } else {
        if (!await networkInfo.isConnected) {
          return Failure(ErrorMessages.noInternetError);
        }
        final profile = await query.get(const GetOptions(source: Source.server));
        return Success(ProfileModel.fromMap(profile.data()!, profile.id));
      }
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, ProfileModel>> updateProfile({
    required ProfileModel profile,
    required String? oldImageUri,
  }) async {
    try {
      ProfileModel? localProfile = profile;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      if (localProfile.profileImage != null && !profile.profileImage.isNetworkImages()) {
        final uploadImages = await FileService().uploadImage(File(localProfile.profileImage!));
        if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
        localProfile = localProfile.copyWith(profileImage: uploadImages.success);
        if (oldImageUri != null) FileService().deleteFile(oldImageUri);
      }
      final profileDoc = fireStore.collection(_profileCollection).doc(localProfile.id);
      await profileDoc.update(localProfile.toMap());

      await updateAllPostsWhenOwnerUpdateProfile(
        userId: localProfile.id!,
        profileImage: localProfile.profileImage,
        username: localProfile.name,
      );
      return Success(localProfile);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateAllPostsWhenOwnerUpdateProfile({
    required String userId,
    String? profileImage,
    required String username,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      final batch = fireStore.batch();
      bool didUpdate = false;

      final postsQuerySnapshot =
          await fireStore.collection(_postCollection).where('userId', isEqualTo: userId).get();
      if (postsQuerySnapshot.docs.isNotEmpty) {
        for (final postDoc in postsQuerySnapshot.docs) {
          final postRef = fireStore.collection(_postCollection).doc(postDoc.id);
          final data = {'username': username};
          if (profileImage != null) data['userImage'] = profileImage;
          batch.update(postRef, data);
          didUpdate = true;
        }
      }

      final servicesQuerySnapshot = await fireStore
          .collection(_servicesCollection)
          .where('userId', isEqualTo: userId)
          .get();
      if (servicesQuerySnapshot.docs.isNotEmpty) {
        for (final serviceDoc in servicesQuerySnapshot.docs) {
          final serviceRef = fireStore.collection(_servicesCollection).doc(serviceDoc.id);
          final data = {'username': username};
          if (profileImage != null) data['userImage'] = profileImage;
          batch.update(serviceRef, data);
          didUpdate = true;
        }
      }

      if (didUpdate) await batch.commit();
      return Success(didUpdate);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deleteAccount({
    required String password,
    String? profileImage,
    required UserAccountTypes userType,
  }) async {
    try {
      DeleteAccountRepos deleteAccountRepos = DeleteAccountRepos(
        fireStore: fireStore,
        networkInfo: networkInfo,
        googleSignIn: googleSignIn,
        auth: auth,
      );

      return await deleteAccountRepos.deleteAccount(
        userType: userType,
        password: password,
        profileImage: profileImage,
      );
    } catch (error) {
      return Failure(FirebaseErrorHandler.filterError(error));
    }
  }
}

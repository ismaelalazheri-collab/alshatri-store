import 'dart:io' as io;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';

import '../../../core/constants/error_messages_constants.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/handel_firebase_errors.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/utils/enums.dart';

abstract class BaseUserRepository {
  Future<Response<String, void>> saveEmailAndUsername({
    required String email,
    required String name,
    required String userId,
  });

  Future<Response<AuthFailuresEnum, UserModel>> isUserAlreadySignIn(String userId);

  Future<Response<AuthFailuresEnum, DocumentSnapshot<Map<String, dynamic>>>> getUser(String userId);

  Future<Response<String, String?>> saveUserInfo({
    required Map<String, dynamic> userInfo,
    required String userID,
    required io.File? imageFile,
  });
}

class UserRepositoryImpl extends BaseUserRepository {
  final FirebaseAuth firebaseAuth;
  final NetworkInfo networkInfo;
  final FirebaseFirestore fireStore;

  UserRepositoryImpl(
      {required this.firebaseAuth, required this.networkInfo, required this.fireStore});

  static const String _usersCollection = FirebaseCollections.users;

  @override
  Future<Response<String, void>> saveEmailAndUsername({
    required String email,
    required String name,
    required String userId,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      if (email.isEmpty) {
        return Failure(ErrorMessages.emptyFieldsError);
      }
      final docRef = fireStore.collection(_usersCollection).doc(userId);
      final existing = await docRef.get();
      final data = <String, dynamic>{'name': name, 'email': email};
      if (!existing.exists) {
        data['createAt'] = FieldValue.serverTimestamp();
      }
      final saveUser = await docRef.set(data, SetOptions(merge: true));
      return Success(saveUser);
    } on FirebaseException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<AuthFailuresEnum, UserModel>> isUserAlreadySignIn(String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(AuthFailuresEnum.noInternet);
      }
      final getUser = await fireStore.collection(_usersCollection).doc(userId).get();
      if (!getUser.exists || getUser.data()?['accountType'] == null) {
        return Failure(AuthFailuresEnum.userNotSignIn);
      }

      return Success(UserModel.fromMap(getUser.data()!, getUser.id));
    } on FirebaseException catch (_) {
      return Failure(AuthFailuresEnum.firebaseError);
    } catch (e) {
      return Failure(AuthFailuresEnum.catchError);
    }
  }

  @override
  Future<Response<AuthFailuresEnum, DocumentSnapshot<Map<String, dynamic>>>> getUser(
      String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(AuthFailuresEnum.noInternet);
      }
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await fireStore.collection(_usersCollection).doc(userId).get();

      if (userDoc.exists == false) {
        return Failure(AuthFailuresEnum.userNotSignIn);
      }
      return Success(userDoc);
    } on FirebaseException catch (_) {
      return Failure(AuthFailuresEnum.firebaseError);
    } catch (e) {
      return Failure(AuthFailuresEnum.catchError);
    }
  }

  @override
  Future<Response<String, String?>> saveUserInfo(
      {required Map<String, dynamic> userInfo, required String userID, io.File? imageFile}) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      if (imageFile != null) {
        final imageUri = await FileService().uploadImage(imageFile);
        userInfo['profileImage'] = imageUri.success;
        if (imageUri is Success) {
          await fireStore.collection(_usersCollection).doc(userID).update(userInfo);
          return Success(imageUri.success!);
        } else {
          return Failure(imageUri.failure.validate());
        }
      } else {
        await fireStore.collection(_usersCollection).doc(userID).update(userInfo);
        return Success(null);
      }
    } on FirebaseException catch (e) {
      return Failure(FirebaseErrorHandler.filterError(e));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }
}

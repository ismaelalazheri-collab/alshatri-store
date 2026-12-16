import 'dart:io';

import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/utils/image/file_service.dart';
import '../../category/data/category_model.dart';
import '../cubit/posts_cubit.dart';
import 'post_model.dart';

abstract class BasePostsRepository {
  Future<Response<String, String>> addPost(PostModel post);

  Future<Response<String, PostModel>> getPost(String postID);
  Query<PostModel> getAllPosts({
    CategoryModel? categoryType,
    required SortPostsTypes sortPostsBy,
    String? searchText,
  });
  Stream<List<PostModel>> getPostsWithLimit({
    int limit,
    String? userId,
    required UserAccountTypes userAccountTypes,
  });

  Future<Response<String, bool>> updatePost({
    required PostModel post,
    required String? oldImageUri,
  });

  // Add this method for liking/unLiking a post
  Future<Response<String, bool>> toggleLikePost({required String postId, required String userId});

  Future<Response<String, bool>> deletePost(String postId);
}

class PostRepositoryImpl extends BasePostsRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  static const String _postCollection = FirebaseCollections.posts;
  PostRepositoryImpl({required this.fireStore, required this.networkInfo});

  @override
  Future<Response<String, String>> addPost(PostModel post) async {
    try {
      PostModel localPost = post;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      if (!post.imageUrl.isEmptyOrNull) {
        final uploadImages = await FileService().uploadImage(File(post.imageUrl!));
        if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
        localPost = post.copyWith(imageUrl: uploadImages.success);
      }
      final toolRef = await fireStore.collection(_postCollection).add(localPost.toMap());
      return Success(toolRef.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, PostModel>> getPost(String postID) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final postDoc = await fireStore.collection(_postCollection).doc(postID).get();
      if (!postDoc.exists) return Failure('Post not found');

      final postData = postDoc.data() as Map<String, dynamic>;
      // final likedByUsers = await _getLikedUsersDetails(postData['likedBy'] ?? []);

      return Success(PostModel.fromMap(postData, postID));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updatePost({
    required PostModel post,
    required String? oldImageUri,
  }) async {
    try {
      PostModel? localPost = post;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      if (!post.imageUrl.isNetworkImages()) {
        final uploadImages = await FileService().uploadImage(File(localPost.imageUrl!));
        if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
        localPost = localPost.copyWith(imageUrl: uploadImages.success);
        if (oldImageUri != null) FileService().deleteFile(oldImageUri);
      }
      final toolDoc = fireStore.collection(_postCollection).doc(localPost.id);
      await toolDoc.update(localPost.toMap());
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Query<PostModel> getAllPosts({
    CategoryModel? categoryType,
    required SortPostsTypes sortPostsBy,
    String? searchText,
  }) {
    Query<Map<String, dynamic>> query = fireStore.collection(_postCollection);

    if (categoryType != null) {
      query = query.where('category.name', isEqualTo: categoryType.name);
    }

    switch (sortPostsBy) {
      case SortPostsTypes.likes:
        query = query.orderBy('likes', descending: true);
        break;
      case SortPostsTypes.alphabetically:
        query = query.orderBy('username', descending: true);
        break;
      case SortPostsTypes.recentlyAdded:
      case SortPostsTypes.defaultType:
        query = query.orderBy('timestamp', descending: true);
        break;
    }
    if (!searchText.isEmptyOrNull) {
      query = query
          .where('username', isGreaterThanOrEqualTo: searchText)
          .where(
            'username',
            isLessThan:
                searchText!.substring(0, searchText.length - 1) +
                String.fromCharCode(searchText.codeUnitAt(searchText.length - 1) + 1),
          );
    }
    return query.withConverter<PostModel>(
      fromFirestore: (snapshot, _) => PostModel.fromMap(snapshot.data()!, snapshot.id),
      toFirestore: (post, _) => post.toMap(),
    );
  }

  @override
  Stream<List<PostModel>> getPostsWithLimit({
    int limit = 4,
    String? userId,
    required UserAccountTypes userAccountTypes,
  }) {
    Query<Map<String, dynamic>> query = fireStore.collection(_postCollection);
    query = query.orderBy('timestamp', descending: true);

    if (userAccountTypes == UserAccountTypes.manager && !userId.isEmptyOrNull) {
      query = query.where('userId', isEqualTo: userId);
    } else {
      query = query.limit(limit);
    }

    return query.snapshots().asyncMap((snapshot) async {
      return snapshot.docs.map((data) => PostModel.fromMap(data.data(), data.id)).toList();
    });
  }

  @override
  Future<Response<String, bool>> toggleLikePost({
    required String postId,
    required String userId,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      // Get the post document
      final postDoc = fireStore.collection(_postCollection).doc(postId);
      final postSnapshot = await postDoc.get();

      if (!postSnapshot.exists) {
        return Failure('Post not found');
      }

      // Get the current list of users who liked the post
      final postData = postSnapshot.data() as Map<String, dynamic>;
      final likedBy = List<String>.from(postData['likedBy'] ?? []);

      // Check if the user already liked the post
      final isLiked = likedBy.contains(userId);

      // Update the likedBy list
      if (isLiked) {
        likedBy.remove(userId); // Unlike the post
      } else {
        likedBy.add(userId); // Like the post
      }

      // Update the post document in Firestore
      await postDoc.update({'likedBy': likedBy, 'likes': likedBy.length});

      return Success(!isLiked); // Return true if liked, false if unLiking
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deletePost(String postId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      // Get the post document
      final postDoc = fireStore.collection(_postCollection).doc(postId);
      final postSnapshot = await postDoc.get();

      if (!postSnapshot.exists) {
        return Failure('Post not found');
      }

      // Delete the post document
      await postDoc.delete();

      // Optionally, delete the associated image from storage (if applicable)
      final postData = postSnapshot.data() as Map<String, dynamic>;
      final imageUrl = postData['imageUrl'] as String?;
      if (imageUrl != null && imageUrl.isNotEmpty) {
        await FileService().deleteFile(imageUrl);
      }

      return Success(true); // Return true if deletion is successful
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

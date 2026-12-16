import 'dart:io';

import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../tools/data/tool_repository.dart';
import 'category_model.dart';

abstract class BaseCategoryRepository {
  Future<Response<String, String>> addCategory(CategoryModel category);
  Future<Response<String, List<CategoryModel>>> getAllCategory({String? parentCategoryId});
  Future<Response<String, List<CategoryModel>>> getAllCategoriesWithoutFilter();

  Future<Response<String, List<CategoryModel>>> getSubcategories(String parentCategoryId);
  Future<Response<String, CategoryModel?>> getCategoryById(String categoryId);

  Future<Response<String, bool>> updateCategory({
    required CategoryModel category,
    required String? oldImageUri,
    required String? oldCategoryName,
  });

  Future<Response<String, bool>> deleteCategory({
    required String categoryId,
    required String categoryImage,
  });

  Future<Response<String, bool>> updateCategoryOrder({
    required String categoryId,
    required int order,
  });

}

class CategoryRepositoryImpl extends BaseCategoryRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  final BaseToolRepository? toolRepository;
  CategoryRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
    this.toolRepository,
  });

  static const String _categoriesCollection = FirebaseCollections.categories;

  @override
  Future<Response<String, String>> addCategory(CategoryModel category) async {
    try {
      CategoryModel? localTool;
      final uploadImages = await FileService().uploadImage(File(category.image));
      if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
      localTool = category.copyWith(image: uploadImages.success);
      final toolRef = await fireStore.collection(_categoriesCollection).add(localTool.toMap());
      return Success(toolRef.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, List<CategoryModel>>> getAllCategory({String? parentCategoryId}) async {
    try {
      Query<Map<String, dynamic>> query = fireStore.collection(_categoriesCollection);
      
      // If parentCategoryId is provided, filter by it. Otherwise, get only main categories (null parentCategoryId)
      if (parentCategoryId != null) {
        query = query.where('parentCategoryId', isEqualTo: parentCategoryId);
      } else {
        // Get only main categories (parentCategoryId is null or doesn't exist)
        // Note: isNull: true only returns documents where the field exists and is null
        // For backward compatibility, we'll filter in code to include documents without the field
        query = query.where('parentCategoryId', isNull: true);
      }

      final querySnapshot = await query.get();
      var listCategories = querySnapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();

      // For main categories (parentCategoryId == null), also include documents without the field
      // This handles backward compatibility with old documents
      if (parentCategoryId == null) {
        final allQuerySnapshot = await fireStore.collection(_categoriesCollection).get();
        final allCategories = allQuerySnapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .toList();
        
        // Filter to get only main categories (no parentCategoryId or parentCategoryId is null)
        listCategories = allCategories
            .where((category) => category.parentCategoryId == null || category.parentCategoryId!.isEmpty)
            .toList();
      }

      // Sort by order
      listCategories.sort((a, b) => a.order.compareTo(b.order));

      return Success(listCategories);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, List<CategoryModel>>> getAllCategoriesWithoutFilter() async {
    try {
      final querySnapshot = await fireStore.collection(_categoriesCollection).get();
      final listCategories = querySnapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
      // Sort by order
      listCategories.sort((a, b) => a.order.compareTo(b.order));
      return Success(listCategories);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, List<CategoryModel>>> getSubcategories(String parentCategoryId) async {
    try {
      final querySnapshot = await fireStore
          .collection(_categoriesCollection)
          .where('parentCategoryId', isEqualTo: parentCategoryId)
          .get();

      final subcategories = querySnapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();

      // Sort by order
      subcategories.sort((a, b) => a.order.compareTo(b.order));

      return Success(subcategories);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, CategoryModel?>> getCategoryById(String categoryId) async {
    try {
      final docSnapshot = await fireStore
          .collection(_categoriesCollection)
          .doc(categoryId)
          .get();

      if (!docSnapshot.exists) {
        return Success(null);
      }

      final category = CategoryModel.fromMap(docSnapshot.data()!, docSnapshot.id);
      return Success(category);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateCategory({
    required CategoryModel category,
    required String? oldImageUri,
    required String? oldCategoryName,
  }) async {
    try {
      CategoryModel? localCategory = category;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      if (!category.image.isNetworkImages()) {
        final uploadImages = await FileService().uploadImage(File(localCategory.image));
        if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
        localCategory = localCategory.copyWith(image: uploadImages.success);
        if (oldImageUri != null) FileService().deleteFile(oldImageUri);
      }
      final toolDoc = fireStore.collection(_categoriesCollection).doc(localCategory.id);
      await toolDoc.update(localCategory.toMap());
      
      // Update all tools that use this category
      if (toolRepository != null && oldCategoryName != null) {
        final updateToolsResponse = await toolRepository!.updateToolsCategory(
          oldCategoryName: oldCategoryName,
          newCategory: localCategory,
        );
        if (updateToolsResponse is Failure) {
          // Log error but don't fail the category update
          debugPrint('Error updating tools category: ${updateToolsResponse.failure}');
        }
      }
      
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deleteCategory({
    required String categoryId,
    required String categoryImage,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_categoriesCollection).doc(categoryId).delete();
      FileService().deleteFile(categoryImage);
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateCategoryOrder({
    required String categoryId,
    required int order,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_categoriesCollection).doc(categoryId).update({'order': order});
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

}

import 'dart:io';

import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:building_materials/core/utils/search_keywords_builder.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../auth/data/models/user_model.dart';
import '../../category/data/category_model.dart';
import '../cubit/tools_cubit.dart';
import 'tool_model.dart';

abstract class BaseToolRepository {
  Future<Response<String, String>> addTool(ToolModel tool);
  Query<Map<String, dynamic>> getAllTools({
    required String ownerId,
    required List<String>? categoryNames,
    String? companyName,
    required SortToolTypes sortToolBy,
  });

  /// جلب الأدوات لعدة أسماء أقسام (أكثر من حدّ [whereIn] في استعلام واحد) مع دمج النتائج.
  Future<Response<String, List<ToolModel>>> fetchToolsByCategoryNames(List<String> categoryNames);

  Future<Response<String, ToolModel>> getTool(String ownerId);
  Future<Response<String, ToolModel>> getToolById(String toolId);
  Future<Response<String, bool>> updateTool({
    required ToolModel tool,
    final List<String>? oldImages,
  });

  Future<Response<String, bool>> deleteTool({
    required String toolId,
    required List<String> toolImage,
  });
  Future<Response<String, List<ToolModel>>> searchToolsByName(String name);

  /// هجرة لمرّة واحدة لإضافة حقل `keywords` لكل المستندات الحالية في
  /// مجموعة `buildingTools` بناءً على اسم كل أداة.
  Future<Response<String, int>> migrateToolsKeywords({bool force = false});
  Future<Response<String, bool>> updateToolsCategory({
    required String oldCategoryName,
    required CategoryModel newCategory,
  });

  Future<Response<String, bool>> updateToolsCompanyName({
    required String oldCompanyName,
    required String newCompanyName,
  });

  Future<Response<String, bool>> updateToolBestSeller({
    required String toolId,
    required int bestSeller,
  });

  Future<Response<String, bool>> updateToolOrder({required String toolId, required int order});

  Stream<List<ToolModel>> getToolsWithLimit({
    int limit,
    bool bestSeller,
    required String userId,
    required UserAccountTypes userAccountTypes,
  });
}

class ToolRepositoryImpl extends BaseToolRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  ToolRepositoryImpl({required this.fireStore, required this.networkInfo});

  static const String _toolCollection = FirebaseCollections.buildingTools;

  @override
  Future<Response<String, String>> addTool(ToolModel tool) async {
    try {
      ToolModel? localTool;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final uploadImages = await _uploadDressesImages(tool.images);
      if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
      // إعادة توليد keywords من الاسم لضمان مزامنتها مع الاسم النهائي.
      localTool = tool.copyWith(
        images: uploadImages.success,
        keywords: SearchKeywordsBuilder.build(tool.name),
      );
      final toolRef = await fireStore.collection(_toolCollection).add(localTool.toMap());
      return Success(toolRef.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  Future<Response<String, List<String>>> _uploadDressesImages(List<String> hallImages) async {
    hallImages.removeWhere((uri) => uri.isNetworkImages());
    List<String> imageUploaded = [];
    for (String image in hallImages) {
      final uploadImages = await FileService().uploadImage(File(image));
      if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
      imageUploaded.add(uploadImages.success.validate());
    }
    return Success(imageUploaded);
  }

  static const int _kWhereInMax = 10;

  @override
  Query<Map<String, dynamic>> getAllTools({
    required String ownerId,
    required List<String>? categoryNames,
    String? companyName,
    required SortToolTypes sortToolBy,
  }) {
    Query<Map<String, dynamic>> query = fireStore.collection(_toolCollection);
    if (categoryNames != null && categoryNames.isNotEmpty) {
      if (categoryNames.length == 1) {
        query = query.where('category.name', isEqualTo: categoryNames.first);
      } else if (categoryNames.length <= _kWhereInMax) {
        query = query.where('category.name', whereIn: categoryNames);
      } else {
        throw StateError(
          'Use fetchToolsByCategoryNames when more than $_kWhereInMax category names.',
        );
      }
    }
    if (companyName != null && companyName.isNotEmpty) {
      query = query.where('companyName', isEqualTo: companyName);
    }

    // مع whereIn على أكثر من قيمة، تجنّب orderBy هنا لتقليل الحاجة لفهارس مركّبة؛ الترتيب في الواجهة.
    if (categoryNames == null || categoryNames.length <= 1) {
      query = query.orderBy('timestamp', descending: true);
    }

    return query;
  }

  @override
  Future<Response<String, List<ToolModel>>> fetchToolsByCategoryNames(
    List<String> categoryNames,
  ) async {
    try {
      final unique = categoryNames.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
      if (unique.isEmpty) {
        return Success([]);
      }
      final Map<String, ToolModel> byId = {};
      for (var i = 0; i < unique.length; i += _kWhereInMax) {
        final end = i + _kWhereInMax > unique.length ? unique.length : i + _kWhereInMax;
        final chunk = unique.sublist(i, end);
        Query<Map<String, dynamic>> q = fireStore.collection(_toolCollection);
        if (chunk.length == 1) {
          q = q.where('category.name', isEqualTo: chunk.first);
        } else {
          q = q.where('category.name', whereIn: chunk);
        }
        final snap = await q.get();
        for (final doc in snap.docs) {
          byId[doc.id] = ToolModel.fromMap(doc.data(), doc.id);
        }
      }
      final list = byId.values.toList();
      list.sort((a, b) => a.order.compareTo(b.order));
      return Success(list);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, ToolModel>> getTool(String ownerId) async {
    try {
      final query = fireStore.collection(_toolCollection).where('ownerId', isEqualTo: ownerId);
      final response = await query.get();
      final tool = ToolModel.fromMap(response.docs.first.data(), response.docs.first.id);
      return Success(tool);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, ToolModel>> getToolById(String toolId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final doc = await fireStore.collection(_toolCollection).doc(toolId).get();
      if (!doc.exists || doc.data() == null) {
        return Failure('الأداة غير موجودة');
      }
      return Success(ToolModel.fromMap(doc.data()!, doc.id));
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, bool>> updateTool({
    required ToolModel tool,
    final List<String>? oldImages,
  }) async {
    try {
      ToolModel? localTool = tool;
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      bool isHasNewImages = tool.images.any((data) => !data.isNetworkImages());

      if (isHasNewImages) {
        // Upload new images
        final newImages = tool.images.where((uri) => !uri.isNetworkImages()).toList();

        final responseHallImagesUploaded = await _uploadDressesImages(newImages);
        if (responseHallImagesUploaded is Failure) {
          return Failure(responseHallImagesUploaded.failure.validate());
        }
        final notDeletedImages = tool.images.where((images) => images.isNetworkImages());
        List<String> margeCurrentImagesWithNewImages = [
          ...notDeletedImages,
          ...responseHallImagesUploaded.success as List<String>,
        ];

        localTool = tool.copyWith(images: margeCurrentImagesWithNewImages);
      } else {
        localTool = tool;
      }
      // ضمان تحديث كلمات البحث عند أي تعديل (خصوصاً عند تغيير الاسم).
      localTool = localTool.copyWith(keywords: SearchKeywordsBuilder.build(localTool.name));
      // Only delete storage files for images that were removed from the tool (not still in [localTool.images]).
      // Never delete the previous image list on metadata-only updates (e.g. price), or all URLs break.
      if (!oldImages.isEmptyOrNull) {
        final keptUrls = localTool.images.toSet();
        final urlsRemovedFromTool = oldImages!
            .where((url) => url.isNetworkImages() && !keptUrls.contains(url))
            .toList();
        if (urlsRemovedFromTool.isNotEmpty) {
          final isDeletedHallImages = await deleteDressesImages(urlsRemovedFromTool);
          if (isDeletedHallImages is Failure) {
            return Failure(isDeletedHallImages.failure.validate());
          }
        }
      }

      final toolDoc = fireStore.collection(_toolCollection).doc(localTool.id);
      await toolDoc.update(localTool.toMap());
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<Response<String, bool>> deleteDressesImages(List<String> oldHallImages) async {
    try {
      for (String image in oldHallImages) {
        await FileService().deleteFile(image);
      }

      return Success(true);
    } catch (e) {
      debugPrint(e.toString());
      return Failure(e.toString());
    }
  }

  @override
  Stream<List<ToolModel>> getToolsWithLimit({
    int limit = 4,
    required String userId,
    required UserAccountTypes userAccountTypes,
    bool bestSeller = false,
  }) {
    Query<Map<String, dynamic>> query = fireStore.collection(_toolCollection);
    if (bestSeller) {
      query = query.where('bestSeller', isGreaterThan: 0);
    }
    query = query.orderBy('timestamp', descending: true);
    if (userAccountTypes == UserAccountTypes.manager) {
      query = query.where('ownerId', isEqualTo: userId);
    } else {
      query = query.limit(limit);
    }
    if (bestSeller) {
      query = query.orderBy('bestSeller', descending: true);
    }

    return query.snapshots().asyncMap((snapshot) async {
      return snapshot.docs.map((data) => ToolModel.fromMap(data.data(), data.id)).toList();
    });
  }

  @override
  Future<Response<String, List<ToolModel>>> searchToolsByName(String name) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final normalizedQuery = SearchKeywordsBuilder.normalizeQuery(name);
      final rawQuery = name.trim();
      if (normalizedQuery.isEmpty) {
        return Success(const []);
      }

      // نُنفّذ استعلامين بالتوازي ثم نُوحّد النتائج:
      // 1) arrayContains على keywords: لمطابقة الكلمة كاملة في أي موضع
      //    داخل الاسم (مثلاً "مطاطي" يطابق "عازل مطاطي").
      // 2) range query على name: لدعم البحث بالبادئة كما كان سابقاً
      //    (مثلاً "عا" يطابق "عازل ...").
      final results = await Future.wait([
        fireStore
            .collection(_toolCollection)
            .where('keywords', arrayContains: normalizedQuery)
            .get(),
        fireStore
            .collection(_toolCollection)
            .where('name', isGreaterThanOrEqualTo: rawQuery)
            .where('name', isLessThanOrEqualTo: '$rawQuery\uf8ff')
            .get(),
      ]);

      // الدمج عبر معرّف المستند لتفادي التكرار.
      final Map<String, ToolModel> byId = {};
      for (final snapshot in results) {
        for (final doc in snapshot.docs) {
          byId[doc.id] = ToolModel.fromMap(doc.data(), doc.id);
        }
      }

      return Success(byId.values.toList());
    } catch (e) {
      return Failure('Failed to search tools: $e');
    }
  }

  @override
  Future<Response<String, int>> migrateToolsKeywords({bool force = false}) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final snapshot = await fireStore.collection(_toolCollection).get();
      if (snapshot.docs.isEmpty) return Success(0);

      // يقسّم العمليات على دفعات (Firestore batch limit ≈ 500).
      const int kBatchLimit = 400;
      int updated = 0;

      for (var i = 0; i < snapshot.docs.length; i += kBatchLimit) {
        final end = (i + kBatchLimit > snapshot.docs.length)
            ? snapshot.docs.length
            : i + kBatchLimit;
        final batch = fireStore.batch();
        var batchHasOps = false;

        for (final doc in snapshot.docs.sublist(i, end)) {
          final data = doc.data();
          final name = data['name'] as String? ?? '';
          if (name.isEmpty) continue;

          final hasKeywords = data['keywords'] is List && (data['keywords'] as List).isNotEmpty;
          if (hasKeywords && !force) continue;

          final keywords = SearchKeywordsBuilder.build(name);
          batch.update(doc.reference, {'keywords': keywords});
          batchHasOps = true;
          updated++;
        }

        if (batchHasOps) {
          await batch.commit();
        }
      }

      return Success(updated);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deleteTool({
    required String toolId,
    required List<String> toolImage,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      for (var imageUri in toolImage) {
        FileService().deleteFile(imageUri);
      }
      await fireStore.collection(_toolCollection).doc(toolId).delete();
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateToolsCategory({
    required String oldCategoryName,
    required CategoryModel newCategory,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      // Get all tools with the old category name
      final querySnapshot = await fireStore
          .collection(_toolCollection)
          .where('category.name', isEqualTo: oldCategoryName)
          .get();

      // Update each tool's category
      final batch = fireStore.batch();
      for (var doc in querySnapshot.docs) {
        final toolData = doc.data();
        final toolCategory = CategoryModel.fromMap(toolData['category'] as Map<String, dynamic>);
        final updatedCategory = toolCategory.copyWith(
          id: newCategory.id,
          name: newCategory.name,
          image: newCategory.image,
        );
        batch.update(doc.reference, {'category': updatedCategory.toMap()});
      }

      await batch.commit();
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateToolsCompanyName({
    required String oldCompanyName,
    required String newCompanyName,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      // Get all tools with the old company name
      final querySnapshot = await fireStore
          .collection(_toolCollection)
          .where('companyName', isEqualTo: oldCompanyName)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return Success(true);
      }

      // Update each tool's companyName
      final batch = fireStore.batch();
      for (var doc in querySnapshot.docs) {
        batch.update(doc.reference, {'companyName': newCompanyName});
      }

      await batch.commit();
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateToolBestSeller({
    required String toolId,
    required int bestSeller,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_toolCollection).doc(toolId).update({'bestSeller': bestSeller});
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateToolOrder({
    required String toolId,
    required int order,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_toolCollection).doc(toolId).update({'order': order});
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

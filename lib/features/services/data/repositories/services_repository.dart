import 'dart:io';

import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/networking/firebase_collections.dart';
import 'package:building_materials/core/networking/network_info.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/utils/image/file_service.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:building_materials/features/services/data/models/work_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class BaseServicesRepository {
  Future<Response<String, String>> addService(ServiceModel service);
  Future<Response<String, ServiceModel>> getService(String serviceId);
  Future<Response<String, bool>> updateService({
    required ServiceModel service,
    required List<String> oldImages,
  });
  Future<Response<String, bool>> deleteService(ServiceModel service);

  Query<ServiceModel> getAllServices({
    WorkType? workType,
    String? searchText,
  });

  Future<Response<String, int>> countActiveServicesForUser(String userId);

  Future<Response<String, bool>> updateServiceOrder({
    required String serviceId,
    required int order,
  });
}

class ServicesRepositoryImpl extends BaseServicesRepository {
  ServicesRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
  });

  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  static const String _servicesCollection = FirebaseCollections.services;

  @override
  Future<Response<String, int>> countActiveServicesForUser(String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      final snapshot = await fireStore
          .collection(_servicesCollection)
          .where('userId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .get();

      return Success(snapshot.docs.length);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, String>> addService(ServiceModel service) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      final activeCountResponse = await countActiveServicesForUser(service.userId);
      if (activeCountResponse is Failure<String, int>) {
        return Failure(activeCountResponse.failure.validate());
      }
      final activeCount = (activeCountResponse as Success<String, int>).success;
      if (activeCount >= 10) {
        return Failure('الحد الأقصى للخدمات النشطة هو 10');
      }

      if (service.images.isEmpty) {
        return Failure('يرجى رفع صورة واحدة على الأقل');
      }

      final List<String> uploadedImages = [];
      for (final image in service.images) {
        if (image.isEmpty) continue;
        if (image.isNetworkImages()) {
          uploadedImages.add(image);
          continue;
        }
        final upload = await FileService().uploadImageWithMaxSize(File(image));
        if (upload is Failure<String, String>) return Failure(upload.failure.validate());
        uploadedImages.add((upload as Success<String, String>).success);
      }

      if (uploadedImages.isEmpty) {
        return Failure('يرجى رفع صورة واحدة على الأقل');
      }

      final localService = service.copyWith(
        images: uploadedImages,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final ref = await fireStore.collection(_servicesCollection).add(localService.toMap());
      return Success(ref.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, ServiceModel>> getService(String serviceId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      final doc = await fireStore.collection(_servicesCollection).doc(serviceId).get();
      if (!doc.exists) return Failure('الخدمة غير موجودة');
      return Success(ServiceModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateService({
    required ServiceModel service,
    required List<String> oldImages,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      if (service.images.isEmpty) {
        return Failure('يرجى رفع صورة واحدة على الأقل');
      }

      final List<String> uploadedImages = [];
      for (final image in service.images) {
        if (image.isEmpty) continue;
        if (image.isNetworkImages()) {
          uploadedImages.add(image);
          continue;
        }
        final upload = await FileService().uploadImageWithMaxSize(File(image));
        if (upload is Failure<String, String>) return Failure(upload.failure.validate());
        uploadedImages.add((upload as Success<String, String>).success);
      }

      if (uploadedImages.isEmpty) {
        return Failure('يرجى رفع صورة واحدة على الأقل');
      }

      final local = service.copyWith(images: uploadedImages, updatedAt: DateTime.now());
      await fireStore.collection(_servicesCollection).doc(local.id).update(local.toMap());

      // Delete removed old images
      for (final old in oldImages) {
        if (old.isNetworkImages() && !uploadedImages.contains(old)) {
          await FileService().deleteFile(old);
        }
      }

      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deleteService(ServiceModel service) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }

      await fireStore.collection(_servicesCollection).doc(service.id).delete();

      for (final url in service.images) {
        if (url.isNetworkImages()) {
          await FileService().deleteFile(url);
        }
      }

      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Query<ServiceModel> getAllServices({
    WorkType? workType,
    String? searchText,
  }) {
    Query<Map<String, dynamic>> query = fireStore.collection(_servicesCollection);

    query = query.where('isActive', isEqualTo: true);

    if (workType != null) {
      query = query.where('workType', isEqualTo: workType.firestoreValue);
    }

    final String safeSearch = (searchText ?? '').trim();
    if (safeSearch.isNotEmpty) {
      query = query
          .where('title', isGreaterThanOrEqualTo: safeSearch)
          .where(
            'title',
            isLessThan: safeSearch.substring(0, safeSearch.length - 1) +
                String.fromCharCode(safeSearch.codeUnitAt(safeSearch.length - 1) + 1),
          );
      // Firestore requires the first orderBy to match the range field.
      query = query.orderBy('title').orderBy('order', descending: false);
    } else {
      query = query.orderBy('order', descending: false).orderBy('createdAt', descending: true);
    }

    return _withConverter(query);
  }

  Query<ServiceModel> _withConverter(Query<Map<String, dynamic>> query) {
    return query.withConverter<ServiceModel>(
      fromFirestore: (snapshot, _) => ServiceModel.fromMap(snapshot.data()!, snapshot.id),
      toFirestore: (service, _) => service.toMap(),
    );
  }

  @override
  Future<Response<String, bool>> updateServiceOrder({
    required String serviceId,
    required int order,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_servicesCollection).doc(serviceId).update({'order': order});
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}


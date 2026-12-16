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
import 'company_model.dart';

abstract class BaseCompanyRepository {
  Future<Response<String, String>> addCompany(CompanyModel company);
  Future<Response<String, List<CompanyModel>>> getAllCompanies();
  Future<Response<String, List<CompanyModel>>> getCompaniesLimit(int limit);

  Future<Response<String, bool>> updateCompany({
    required CompanyModel company,
    required String? oldImageUri,
    String? oldCompanyName,
  });

  Future<Response<String, bool>> deleteCompany({
    required String companyId,
    required String companyImage,
  });

  Future<Response<String, bool>> updateCompanyOrder({
    required String companyId,
    required int order,
  });
}

class CompanyRepositoryImpl extends BaseCompanyRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;
  final BaseToolRepository? toolRepository;
  CompanyRepositoryImpl({required this.fireStore, required this.networkInfo, this.toolRepository});

  static const String _companiesCollection = FirebaseCollections.companies;

  @override
  Future<Response<String, String>> addCompany(CompanyModel company) async {
    try {
      CompanyModel? localCompany;
      final uploadImages = await FileService().uploadImage(File(company.image));
      if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
      localCompany = company.copyWith(image: uploadImages.success);
      final companyRef = await fireStore.collection(_companiesCollection).add(localCompany.toMap());
      return Success(companyRef.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, List<CompanyModel>>> getAllCompanies() async {
    try {
      final querySnapshot = await fireStore.collection(_companiesCollection).get();
      final listCompanies = querySnapshot.docs
          .map((doc) => CompanyModel.fromMap(doc.data(), doc.id))
          .toList();
      listCompanies.sort((a, b) => a.order.compareTo(b.order));
      return Success(listCompanies);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, List<CompanyModel>>> getCompaniesLimit(int limit) async {
    try {
      final querySnapshot = await fireStore
          .collection(_companiesCollection)
          .limit(limit)
          .orderBy('order', descending: false)
          .get();
      final listCompanies = querySnapshot.docs
          .map((doc) => CompanyModel.fromMap(doc.data(), doc.id))
          .toList();

      return Success(listCompanies);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, bool>> updateCompany({
    required CompanyModel company,
    required String? oldImageUri,
    String? oldCompanyName,
  }) async {
    try {
      CompanyModel? localCompany = company;

      // Check if the image is a new local file (not a network URL)
      if (!company.image.startsWith('https')) {
        // Upload new image
        final uploadImages = await FileService().uploadImage(File(localCompany.image));
        if (uploadImages is Failure) return Failure(uploadImages.failure.validate());
        localCompany = localCompany.copyWith(image: uploadImages.success);
        // Delete old image if provided (whether it's from Firebase Storage or local)
        if (oldImageUri != null && oldImageUri.isNotEmpty) {
          FileService().deleteFile(oldImageUri);
        }
      } else {
        // Image is a network URL (already uploaded), so no need to upload again
        // But if oldImageUri is provided and different from current, delete it
        if (oldImageUri != null && oldImageUri.isNotEmpty && oldImageUri != company.image) {
          FileService().deleteFile(oldImageUri);
        }
      }
      final companyDoc = fireStore.collection(_companiesCollection).doc(localCompany.id);
      await companyDoc.update(localCompany.toMap());

      // Update all tools that are linked to this company
      if (toolRepository != null &&
          oldCompanyName != null &&
          oldCompanyName.isNotEmpty &&
          oldCompanyName != company.name) {
        debugPrint(
          'Updating tools: oldCompanyName=$oldCompanyName, newCompanyName=${company.name}',
        );
        final updateToolsResponse = await toolRepository!.updateToolsCompanyName(
          oldCompanyName: oldCompanyName,
          newCompanyName: company.name,
        );
        if (updateToolsResponse is Failure) {
          // Log error but don't fail the company update
          debugPrint('Error updating tools company name: ${updateToolsResponse.failure}');
        } else {
          debugPrint('Successfully updated tools company name');
        }
      } else {
        debugPrint(
          'Skipping tools update: toolRepository=${toolRepository != null}, oldCompanyName=$oldCompanyName, company.name=${company.name}',
        );
      }

      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> deleteCompany({
    required String companyId,
    required String companyImage,
  }) async {
    try {
      await fireStore.collection(_companiesCollection).doc(companyId).delete();
      FileService().deleteFile(companyImage);
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateCompanyOrder({
    required String companyId,
    required int order,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_companiesCollection).doc(companyId).update({'order': order});
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

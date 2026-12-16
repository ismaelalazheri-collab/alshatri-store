import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';

abstract class BaseAppVersionRepository {
  Future<Response<String, String?>> getLatestAppVersion();
}

class AppVersionRepositoryImpl implements BaseAppVersionRepository {
  AppVersionRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
  });

  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;

  static const String _collection = 'app_version';
  static const String _documentId = 'TKBWSUz2PAJEJJiI91mN';
  static const String _versionField = 'version';

  @override
  Future<Response<String, String?>> getLatestAppVersion() async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure('No internet connection');
      }
      final snapshot = await fireStore.collection(_collection).doc(_documentId).get();
      final raw = snapshot.data()?[_versionField]?.toString().trim();
      return Success(raw);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

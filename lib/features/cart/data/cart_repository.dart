import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/error_messages_constants.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';

class PersistedCartData {
  const PersistedCartData({
    required this.items,
    this.customerLocation,
    this.paymentMethodName,
  });

  final List<Map<String, dynamic>> items;
  final String? customerLocation;
  final String? paymentMethodName;
}

abstract class BaseCartRepository {
  Future<Response<String, PersistedCartData?>> loadCart(String userId);

  Future<Response<String, void>> saveCart({
    required String userId,
    required List<Map<String, dynamic>> items,
    String? customerLocation,
    String? paymentMethodName,
  });

  Future<Response<String, void>> clearCart(String userId);
}

class CartRepositoryImpl implements BaseCartRepository {
  CartRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
  });

  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;

  static const String _collection = FirebaseCollections.userCarts;

  @override
  Future<Response<String, PersistedCartData?>> loadCart(String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final doc = await fireStore.collection(_collection).doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        return Success<String, PersistedCartData?>(null);
      }
      final data = doc.data()!;
      final rawItems = data['items'];
      final items = <Map<String, dynamic>>[];
      if (rawItems is List) {
        for (final e in rawItems) {
          if (e is Map<String, dynamic>) {
            items.add(Map<String, dynamic>.from(e));
          } else if (e is Map) {
            items.add(Map<String, dynamic>.from(e));
          }
        }
      }
      return Success(
        PersistedCartData(
          items: items,
          customerLocation: data['customerLocation'] as String?,
          paymentMethodName: data['paymentMethod'] as String?,
        ),
      );
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, void>> saveCart({
    required String userId,
    required List<Map<String, dynamic>> items,
    String? customerLocation,
    String? paymentMethodName,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_collection).doc(userId).set({
        'items': items,
        'customerLocation': customerLocation,
        'paymentMethod': paymentMethodName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return Success<String, void>(null);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Future<Response<String, void>> clearCart(String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      await fireStore.collection(_collection).doc(userId).delete();
      return Success<String, void>(null);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }
}

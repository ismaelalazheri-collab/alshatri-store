import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/error_messages_constants.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import 'order_model.dart';

abstract class BaseOrderRepository {
  Future<Response<String, String>> addOrder(OrderModel order);
  Stream<List<OrderModel>> getUserOrders(String userId);
  Future<Response<String, OrderPage>> getOrdersPage({
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  });
  Future<Response<String, OrderModel>> getOrder(String orderId);
  Future<Response<String, bool>> updateOrderStatus(
    String orderId,
    String status, {
    String? reasonForRejection,
    String? confirmationNote,
  });
  Future<Response<String, String?>> getUserDeviceToken(String userId);
}

class OrderPage {
  final List<OrderModel> orders;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;

  const OrderPage({
    required this.orders,
    required this.lastDocument,
    required this.hasMore,
  });
}

class OrderRepositoryImpl extends BaseOrderRepository {
  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;

  OrderRepositoryImpl({required this.fireStore, required this.networkInfo});

  static const String _ordersCollection = FirebaseCollections.orders;

  @override
  Future<Response<String, String>> addOrder(OrderModel order) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final orderRef = await fireStore.collection(_ordersCollection).add(order.toMap());
      return Success(orderRef.id);
    } catch (e) {
      return Failure(ErrorMessages.unknownError);
    }
  }

  @override
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return fireStore
        .collection(_ordersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          final orders = <OrderModel>[];
          for (final doc in snapshot.docs) {
            try {
              orders.add(OrderModel.fromMap(doc.data(), doc.id));
            } catch (_) {}
          }
          return orders;
        });
  }

  @override
  Future<Response<String, OrderPage>> getOrdersPage({
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    try {
      final safeLimit = limit < 1 ? 10 : limit;
      Query<Map<String, dynamic>> query = fireStore
          .collection(_ordersCollection)
          .orderBy('timestamp', descending: true)
          .limit(safeLimit + 1);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      final hasMore = snapshot.docs.length > safeLimit;
      final pageDocs = hasMore ? snapshot.docs.take(safeLimit).toList() : snapshot.docs;
      final orders = <OrderModel>[];

      for (final doc in pageDocs) {
        try {
          orders.add(OrderModel.fromMap(doc.data(), doc.id));
        } catch (_) {}
      }

      return Success(
        OrderPage(
          orders: orders,
          lastDocument: pageDocs.isEmpty ? startAfter : pageDocs.last,
          hasMore: hasMore,
        ),
      );
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, OrderModel>> getOrder(String orderId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final orderDoc = await fireStore.collection(_ordersCollection).doc(orderId).get();
      if (!orderDoc.exists) {
        return Failure('Order not found');
      }
      final orderData = orderDoc.data() as Map<String, dynamic>;
      return Success(OrderModel.fromMap(orderData, orderId));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, bool>> updateOrderStatus(
    String orderId,
    String status, {
    String? reasonForRejection,
    String? confirmationNote,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final updateData = <String, dynamic>{'status': status};
      if (reasonForRejection != null) {
        updateData['reasonForRejection'] = reasonForRejection;
      } else if (status != 'cancelled') {
        updateData['reasonForRejection'] = FieldValue.delete();
      }
      if (confirmationNote != null && confirmationNote.trim().isNotEmpty) {
        updateData['confirmationNote'] = confirmationNote.trim();
      } else {
        updateData['confirmationNote'] = FieldValue.delete();
      }
      await fireStore.collection(_ordersCollection).doc(orderId).update(updateData);
      return Success(true);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Response<String, String?>> getUserDeviceToken(String userId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final userDoc = await fireStore.collection(FirebaseCollections.users).doc(userId).get();
      if (!userDoc.exists) {
        return Failure('User not found');
      }
      final userData = userDoc.data();
      final token = userData?['mtoken'] as String?;
      return Success(token);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

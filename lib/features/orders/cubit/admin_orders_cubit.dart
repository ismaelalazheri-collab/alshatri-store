import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:building_materials/core/services/notifications/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order_model.dart';
import '../data/order_repository.dart';

part 'admin_orders_state.dart';

class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  final BaseOrderRepository orderRepository;
  final FirebaseAuth auth;
  final UserHelper userHelper;
  final NotificationService notificationService;

  AdminOrdersCubit({
    required this.orderRepository,
    required this.auth,
    required this.userHelper,
    required this.notificationService,
  }) : super(AdminOrdersInitial()) {
    loadAllOrders();
  }

  void loadAllOrders() {
    emit(AdminOrdersLoading());
    orderRepository
        .getAllOrders()
        .listen(
          (orders) {
            emit(AdminOrdersLoaded(orders));
          },
          onError: (error) {
            emit(AdminOrdersError(error.toString()));
          },
        );
  }

  Future<void> updateOrderStatus(String orderId, String status, {String? reasonForRejection, String? confirmationNote}) async {
    emit(AdminOrdersLoading());
    
    // Get order to get userId
    final orderResponse = await orderRepository.getOrder(orderId);
    if (orderResponse is Failure) {
      emit(AdminOrdersError(orderResponse.failure ?? 'حدث خطأ في جلب بيانات الطلب'));
      return;
    }
    
    final order = orderResponse.success!;
    
    // Update order status
    final response = await orderRepository.updateOrderStatus(
      orderId,
      status,
      reasonForRejection: reasonForRejection,
      confirmationNote: confirmationNote,
    );
    
    if (response is Success) {
      // Get user device token and send notification
      final tokenResponse = await orderRepository.getUserDeviceToken(order.userId);
      if (tokenResponse is Success && tokenResponse.success != null) {
        try {
          String message;
          String title = 'تحديث حالة الطلب';
          
          if (status == 'confirmed') {
            message = confirmationNote != null && confirmationNote.trim().isNotEmpty
                ? 'تم قبول طلبك بنجاح. ملاحظة: ${confirmationNote.trim()}'
                : 'تم قبول طلبك بنجاح. شكراً لك!';
          } else if (status == 'cancelled') {
            message = reasonForRejection != null 
                ? 'تم رفض طلبك. السبب: $reasonForRejection'
                : 'تم رفض طلبك';
          } else {
            message = 'تم تحديث حالة طلبك إلى: $status';
          }
          
          await notificationService.sendOrderNotification(
            receiverMToken: tokenResponse.success!,
            message: message,
            title: title,
            orderId: orderId,
          );
        } catch (e) {
          // Log error but don't fail the order update
          debugPrint('Error sending notification: $e');
        }
      }
      
      // Orders will be updated automatically through stream
      emit(AdminOrdersSuccess('تم تحديث حالة الطلب بنجاح'));
    } else {
      emit(AdminOrdersError(response.failure ?? 'حدث خطأ غير معروف'));
    }
  }
}


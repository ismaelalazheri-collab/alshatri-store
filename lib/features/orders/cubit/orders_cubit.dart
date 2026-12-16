import 'dart:async';

import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/networking/type_response.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/order_model.dart';
import '../data/order_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final BaseOrderRepository orderRepository;
  final FirebaseAuth auth;
  final UserHelper userHelper;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  OrdersCubit({required this.orderRepository, required this.auth, required this.userHelper})
    : super(OrdersInitial()) {
    loadUserOrders();
  }

  @override
  Future<void> close() {
    _ordersSubscription?.cancel();
    return super.close();
  }

  void loadUserOrders({bool showLoading = false}) {
    final userId = auth.currentUser?.uid;
    if (userId == null) {
      emit(OrdersError('المستخدم غير مسجل دخول'));
      return;
    }

    // Only show loading if explicitly requested or if we're in initial state
    if (showLoading || state is OrdersInitial) {
      emit(OrdersLoading());
    }

    _ordersSubscription?.cancel();
    _ordersSubscription = orderRepository
        .getUserOrders(userId)
        .listen(
          (orders) {
            if (!isClosed) emit(OrdersLoaded(orders));
          },
          onError: (error) {
            if (!isClosed) emit(OrdersError(error.toString()));
          },
        );
  }

  Future<void> cancelOrder(String orderId) async {
    // Preserve current orders if we have them
    final currentOrders = state is OrdersLoaded ? (state as OrdersLoaded).orders : <OrderModel>[];
    
    // Emit cancelling state to show loading without clearing the list
    emit(OrdersCancelling(currentOrders));
    
    final response = await orderRepository.updateOrderStatus(orderId, 'cancelled');
    
    if (response is Failure) {
      // Restore previous state on error
      if (currentOrders.isNotEmpty) {
        emit(OrdersLoaded(currentOrders));
      } else {
        emit(OrdersError(response.failure ?? 'حدث خطأ في إلغاء الطلب'));
      }
    }
    // If successful, the stream will automatically update the orders list
    // The stream listener will emit OrdersLoaded with the updated list
  }
}

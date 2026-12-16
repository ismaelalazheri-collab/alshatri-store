part of 'admin_orders_cubit.dart';

sealed class AdminOrdersState {}

final class AdminOrdersInitial extends AdminOrdersState {}

final class AdminOrdersLoading extends AdminOrdersState {}

final class AdminOrdersLoaded extends AdminOrdersState {
  final List<OrderModel> orders;

  AdminOrdersLoaded(this.orders);
}

final class AdminOrdersError extends AdminOrdersState {
  final String message;

  AdminOrdersError(this.message);
}

final class AdminOrdersSuccess extends AdminOrdersState {
  final String message;

  AdminOrdersSuccess(this.message);
}


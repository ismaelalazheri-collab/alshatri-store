part of 'cart_cubit.dart';

sealed class CartState {}

final class CartInitial extends CartState {}

final class CartLoadingState extends CartState {}

final class CartLoadErrorState extends CartState {
  CartLoadErrorState(this.message);

  final String message;
}

final class CartRemoteSaveFailedState extends CartState {
  CartRemoteSaveFailedState(this.message);

  final String message;
}

final class OnAddOrderState extends CartState {}

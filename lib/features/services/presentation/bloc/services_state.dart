part of 'services_cubit.dart';

sealed class ServicesState {
  const ServicesState();
}

final class ServicesInitial extends ServicesState {}

final class OnServicesFilterChanged extends ServicesState {}

final class AddServiceLoadingState extends ServicesState {}

final class AddServiceSuccessState extends ServicesState {
  final String serviceId;
  const AddServiceSuccessState({required this.serviceId});
}

final class AddServiceErrorState extends ServicesState {
  final String error;
  const AddServiceErrorState({required this.error});
}

final class UpdateServiceLoadingState extends ServicesState {}

final class UpdateServiceSuccessState extends ServicesState {}

final class UpdateServiceErrorState extends ServicesState {
  final String error;
  const UpdateServiceErrorState({required this.error});
}

final class DeleteServiceLoadingState extends ServicesState {}

final class DeleteServiceSuccessState extends ServicesState {}

final class DeleteServiceErrorState extends ServicesState {
  final String error;
  const DeleteServiceErrorState({required this.error});
}

final class UpdateServiceOrderLoadingState extends ServicesState {
  final String serviceId;
  const UpdateServiceOrderLoadingState({required this.serviceId});
}

final class UpdateServiceOrderSuccessState extends ServicesState {
  final String serviceId;
  const UpdateServiceOrderSuccessState({required this.serviceId});
}

final class UpdateServiceOrderErrorState extends ServicesState {
  final String error;
  const UpdateServiceOrderErrorState({required this.error});
}


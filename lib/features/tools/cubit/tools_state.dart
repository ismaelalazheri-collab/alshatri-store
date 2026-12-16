part of 'tools_cubit.dart';

sealed class ToolsState {
  const ToolsState();
}

final class ToolsInitial extends ToolsState {}

// Add Tool
final class AddToolLoadingState extends ToolsState {}

final class AddToolSuccessState extends ToolsState {}

final class AddToolErrorState extends ToolsState {
  final String error;

  AddToolErrorState({required this.error});
}

//Update Tool
class UpdateToolLoadingState extends ToolsState {}

class UpdateToolSuccessState extends ToolsState {}

class UpdateToolErrorState extends ToolsState {
  final String error;

  UpdateToolErrorState({required this.error});
}

//Delete Tool
class DeleteToolLoadingState extends ToolsState {}

class DeleteToolSuccessState extends ToolsState {}

class DeleteToolErrorState extends ToolsState {
  final String error;

  DeleteToolErrorState({required this.error});
}
class OnChangeFilter extends ToolsState {}
class OnChangeAddType extends ToolsState {}

//Update Best Seller
class UpdateBestSellerLoadingState extends ToolsState {
  final String toolId;

  UpdateBestSellerLoadingState({required this.toolId});
}

class UpdateBestSellerSuccessState extends ToolsState {}

class UpdateBestSellerErrorState extends ToolsState {
  final String error;

  UpdateBestSellerErrorState({required this.error});
}

//Update Tool Order
class UpdateToolOrderLoadingState extends ToolsState {
  final String toolId;

  UpdateToolOrderLoadingState({required this.toolId});
}

class UpdateToolOrderSuccessState extends ToolsState {
  final String toolId;

  UpdateToolOrderSuccessState({required this.toolId});
}

class UpdateToolOrderErrorState extends ToolsState {
  final String error;

  UpdateToolOrderErrorState({required this.error});
}

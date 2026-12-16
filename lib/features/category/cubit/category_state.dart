part of 'category_cubit.dart';

sealed class CategoryState {}

final class CategoryInitial extends CategoryState {}

// Add Category
final class AddCategoryLoadingState extends CategoryState {}

final class AddCategorySuccessState extends CategoryState {}

final class AddCategoryErrorState extends CategoryState {
  final String error;

  AddCategoryErrorState({required this.error});
}

//Update Category
class UpdateCategoryLoadingState extends CategoryState {}

class UpdateCategorySuccessState extends CategoryState {}

class UpdateCategoryErrorState extends CategoryState {
  final String error;

  UpdateCategoryErrorState({required this.error});
}

//Get Category
class GetCategoryLoadingState extends CategoryState {}

class GetCategorySuccessState extends CategoryState {
  final List<CategoryModel> categories;

  GetCategorySuccessState({required this.categories});
}

class GetCategoryErrorState extends CategoryState {
  final String error;

  GetCategoryErrorState({required this.error});
}

//Delete Category
class DeleteCategoryLoadingState extends CategoryState {}

class DeleteCategorySuccessState extends CategoryState {}

class DeleteCategoryErrorState extends CategoryState {
  final String error;

  DeleteCategoryErrorState({required this.error});
}

class OnChangeFilter extends CategoryState {}

//Get Subcategories
class GetSubcategoriesLoadingState extends CategoryState {}

class GetSubcategoriesSuccessState extends CategoryState {
  final List<CategoryModel> subcategories;

  GetSubcategoriesSuccessState({required this.subcategories});
}

class GetSubcategoriesErrorState extends CategoryState {
  final String error;

  GetSubcategoriesErrorState({required this.error});
}

//Update Category Order
class UpdateCategoryOrderLoadingState extends CategoryState {
  final String categoryId;

  UpdateCategoryOrderLoadingState({required this.categoryId});
}

class UpdateCategoryOrderSuccessState extends CategoryState {
  final String categoryId;

  UpdateCategoryOrderSuccessState({required this.categoryId});
}

class UpdateCategoryOrderErrorState extends CategoryState {
  final String error;

  UpdateCategoryOrderErrorState({required this.error});
}

import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/shared/validate.dart';
import '../data/category_model.dart';
import '../data/category_repository.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit({required this.auth, required this.categoryRepository, required this.userHelper})
    : super(CategoryInitial());

  final FirebaseAuth auth;
  List<CategoryModel> categories = [];
  List<CategoryModel> subcategories = [];
  final UserHelper userHelper;
  final BaseCategoryRepository categoryRepository;

  CategoryModel? categoryCategory;
  late TextEditingController nameCategoryController;
  late TextEditingController locationController;
  late TextEditingController priceController;

  void addCategory(CategoryModel category) async {
    emit(AddCategoryLoadingState());
    final response = await categoryRepository.addCategory(category);
    if (response is Success) {
      emit(AddCategorySuccessState());
    } else {
      emit(AddCategoryErrorState(error: response.failure.validate()));
    }
  }

  void getAllCategories() async {
    emit(GetCategoryLoadingState());
    final response = await categoryRepository.getAllCategory();
    if (response is Success && !isClosed) {
      categories = response.success ?? [];
      emit(GetCategorySuccessState(categories: categories));
    } else {
      if (!isClosed) emit(GetCategoryErrorState(error: response.failure.validate()));
    }
  }

  void getAllCategoriesWithoutFilter() async {
    emit(GetCategoryLoadingState());
    final response = await categoryRepository.getAllCategoriesWithoutFilter();
    if (response is Success && !isClosed) {
      categories = response.success ?? [];
      emit(GetCategorySuccessState(categories: categories));
    } else {
      if (!isClosed) {
        emit(GetCategoryErrorState(error: response.failure.validate()));
      }
    }
  }

  void getSubcategories(String parentCategoryId) async {
    emit(GetSubcategoriesLoadingState());
    final response = await categoryRepository.getSubcategories(parentCategoryId);
    if (response is Success && !isClosed) {
      subcategories = response.success ?? [];
      emit(GetSubcategoriesSuccessState(subcategories: subcategories));
    } else {
      if (!isClosed) emit(GetSubcategoriesErrorState(error: response.failure.validate()));
    }
  }

  Future<bool> hasSubcategories(String categoryId) async {
    final response = await categoryRepository.getSubcategories(categoryId);
    if (response is Success) {
      return (response.success ?? []).isNotEmpty;
    }
    return false;
  }

  Future<CategoryModel?> getCategoryById(String categoryId) async {
    final response = await categoryRepository.getCategoryById(categoryId);
    if (response is Success) {
      return response.success;
    }
    return null;
  }

  void updateCategory(CategoryModel category, String? oldImages, {String? oldCategoryName}) async {
    emit(UpdateCategoryLoadingState());
    final response = await categoryRepository.updateCategory(
      category: category,
      oldImageUri: oldImages,
      oldCategoryName: oldCategoryName,
    );
    if (response is Success && !isClosed) {
      emit(UpdateCategorySuccessState());
    } else {
      emit(UpdateCategoryErrorState(error: response.failure.validate()));
    }
  }

  void deleteCategory({required String categoryImage, required String categoryId}) async {
    emit(DeleteCategoryLoadingState());
    final response = await categoryRepository.deleteCategory(
      categoryImage: categoryImage,
      categoryId: categoryId,
    );
    if (response is Success) {
      emit(DeleteCategorySuccessState());
    } else {
      emit(DeleteCategoryErrorState(error: response.failure.validate()));
    }
  }

  void changeCategoryType(CategoryModel value) {
    categoryCategory = value;
  }

  Future<void> updateCategoryOrder({required String categoryId, required int order}) async {
    emit(UpdateCategoryOrderLoadingState(categoryId: categoryId));
    final response = await categoryRepository.updateCategoryOrder(
      categoryId: categoryId,
      order: order,
    );
    if (response is Success) {
      // Update local category
      final categoryIndex = categories.indexWhere((cat) => cat.id == categoryId);
      if (categoryIndex != -1) {
        categories[categoryIndex] = categories[categoryIndex].copyWith(order: order);
        // Sort categories by order
        categories.sort((a, b) => a.order.compareTo(b.order));
        emit(GetCategorySuccessState(categories: categories));
      }
      emit(UpdateCategoryOrderSuccessState(categoryId: categoryId));
    } else {
      emit(UpdateCategoryOrderErrorState(error: response.failure.validate()));
    }
  }

  String? validateNameCategory() {
    return InputValidation.validationTextField(
      controller: nameCategoryController,
      error: 'يجب إدخال اسم القسم.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٣٠ حرف كحد أقصى.",
      main: 3,
      max: 30,
    );
  }

  String? validateLocationCategory() {
    return InputValidation.validationTextField(
      controller: locationController,
      error: 'يجب إدخال موقع القسم.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٣٠ حرف كحد أقصى.",
      main: 3,
      max: 30,
    );
  }

  @override
  Future<void> close() {
    categories.clear();
    subcategories.clear();
    return super.close();
  }
}

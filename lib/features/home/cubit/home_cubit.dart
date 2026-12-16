import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../category/data/category_repository.dart';
import '../../posts/cubit/posts_cubit.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required this.categoryRepository}) : super(HomeInitial());

  int sortSelectedIndex = 0;
  TabController? tabController;
  late final TextEditingController homeSearchController;

  final BaseCategoryRepository categoryRepository;

  ValueNotifier<int> selectedDepartmentIndex = ValueNotifier(0);
  SortPostsTypes sortPostsTypes = SortPostsTypes.defaultType;
  int departmentDataCount = 0;
  int selectedIndex = 0;
  String? lastRoomEntered;
  static const int _indexToolView = 1;
  static const int _indexPostView = 3;
  /// index of "طلباتي" (My Orders) in the bottom navigation bar
  static const int ordersTabIndex = 3;
  bool isAdmin = false;
  void checkISAdmin(bool isAdminType) => isAdmin = isAdminType;

  void onSelectedIndex(int index) {
    if (index == selectedIndex) return;
    clearLastRoomEntered();
    selectedIndex = index;
    tabController?.animateTo(index);
    selectedDepartmentIndex.value = 0;
    emit(OnSelectIndexState());
  }

  // void getAllCategories() async {
  //   emit(GetCategoryLoadingState());
  //   final response = await categoryRepository.getAllCategory();
  //   if (response is Success && !isClosed) {
  //     emit(GetCategorySuccessState(categories: response.success ?? []));
  //   } else {
  //     emit(GetCategoryErrorState(error: response.failure.validate()));
  //   }
  // }

  void goToToolView() {
    selectedIndex = _indexToolView;
    tabController?.animateTo(_indexToolView);
    emit(OnSelectIndexState());
  }

  void viewMorePosts() {
    selectedIndex = _indexPostView;
    tabController?.animateTo(_indexPostView);
    emit(OnSelectIndexState());
  }

  void updateLastRoomEntered(String roomId) => lastRoomEntered = roomId;

  void clearLastRoomEntered() => lastRoomEntered = null;

  @override
  Future<void> close() {
    selectedDepartmentIndex.dispose();
    clearLastRoomEntered();
    return super.close();
  }
}

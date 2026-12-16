import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/notifications/notification_service.dart';
import 'package:building_materials/features/category/data/category_model.dart';
import 'package:building_materials/features/posts/data/post_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/networking/type_response.dart';
import '../../../core/shared/validate.dart';
import '../data/post_repository.dart';

part 'posts_state.dart';

enum SortPostsTypes {
  defaultType(title: 'الافتراضي'),
  alphabetically(title: 'ترتيب أبجدي'),
  likes(title: 'الأكثر إعجابًا'),
  recentlyAdded(title: 'المضاف مؤخراً');

  final String title;

  const SortPostsTypes({required this.title});
}

class PostsCubit extends Cubit<PostsState> {
  PostsCubit({
    required this.postsRepository,
    required this.auth,
    required this.userHelper,
    required this.notificationService,
  }) : super(PostsInitial());
  final BasePostsRepository postsRepository;
  final FirebaseAuth auth;
  final UserHelper userHelper;
  final NotificationService notificationService;
  late TextEditingController descriptionController;
  late TextEditingController searchController;

  SortPostsTypes sortPostsBy = SortPostsTypes.defaultType;
  CategoryModel? postCategoryType;
  ValueNotifier<CategoryModel> categoryTypeNotifier = ValueNotifier(CategoryModel.empty());

  Query<PostModel> getAllPosts([SortPostsTypes? customSort]) {
    return postsRepository.getAllPosts(
      categoryType: postCategoryType,
      sortPostsBy: customSort ?? sortPostsBy,
      searchText: searchController.text,
    );
  }

  void addPost(PostModel post) async {
    emit(AddPostLoadingState());
    final response = await postsRepository.addPost(post);
    if (response is Success) {
      final postId = response.success;
      _sendOfferNotificationToAllCustomers(
        title: 'عرض جديد',
        body: _truncateDescription(post.description),
        postId: postId,
      );
      emit(AddPostSuccessState());
    } else {
      emit(AddPostErrorState(error: response.failure.validate()));
    }
  }

  /// إرسال إشعار العرض الجديد لجميع المشتركين في قناة العروض (لا يمنع نجاح الإضافة عند فشل الإشعار)
  Future<void> _sendOfferNotificationToAllCustomers({
    required String title,
    required String body,
    String? postId,
  }) async {
    try {
      await notificationService.sendOfferNotificationToTopic(
        title: title,
        body: body,
        postId: postId,
      );
    } catch (_) {
      // عدم إظهار خطأ للمستخدم؛ الإشعار ثانوي ولا يؤثر على نجاح إضافة العرض
    }
  }

  static String _truncateDescription(String description, [int maxLength = 80]) {
    if (description.length <= maxLength) return description;
    return '${description.substring(0, maxLength)}...';
  }

  Stream<List<PostModel>> getPostsWithLimit() {
    return postsRepository.getPostsWithLimit(
      limit: 5,
      userAccountTypes: userHelper.getAccountType(),
      userId: auth.currentUser?.uid,
    );
  }

  void getPost(String offerID) async {
    emit(GetPostLoadingState());
    final responsePost = await postsRepository.getPost(offerID);
    if (responsePost is Success<String, PostModel>) {
      if (!isClosed) emit(GetPostSuccessState(post: responsePost.success));
    } else {
      if (!isClosed) emit(GetPostErrorState(error: responsePost.failure.validate()));
    }
  }

  void deletePost(String postId) async {
    emit(DeletePostLoadingState());
    final responsePost = await postsRepository.deletePost(postId);
    if (responsePost is Success) {
      if (!isClosed) emit(DeletePostSuccessState());
    } else {
      if (!isClosed) emit(DeletePostErrorState(error: responsePost.failure.validate()));
    }
  }

  void likeOrUnLikePost(String postId) async {
    emit(LikeOrUnLikingPostLoadingState());
    final responsePost = await postsRepository.toggleLikePost(
      userId: auth.currentUser!.uid,
      postId: postId,
    );
    if (responsePost is Success) {
      if (!isClosed) emit(LikeOrUnLikingPostSuccessState());
    } else {
      if (!isClosed) emit(LikeOrUnLikingPostErrorState(error: responsePost.failure.validate()));
    }
  }

  void updatePost(PostModel post, String? oldImages) async {
    emit(UpdatePostLoadingState());
    final response = await postsRepository.updatePost(post: post, oldImageUri: oldImages);
    if (response is Success) {
      emit(UpdatePostSuccessState());
    } else {
      emit(UpdatePostErrorState(error: response.failure.validate()));
    }
  }

  String? validateDescriptionPost() {
    return InputValidation.validationTextField(
      controller: descriptionController,
      error: 'حقل العروض يجيب أن لا يكون فارغاً.',
      lengthMinError: 'يجب إدخال ٣ أحرف كحد أدنى.',
      lengthMaxError: "يجب إدخال ٢٠٠٠ حرف كحد أقصى.",
      main: 3,
      max: 2000,
    );
  }

  void filterByCategoryType(CategoryModel category, bool unFiltered) {
    if (unFiltered) {
      postCategoryType = null;
    } else {
      postCategoryType = category;
    }
    emit(OnFilterByCategory());
  }

  void changeFilter(SortPostsTypes value) {
    sortPostsBy = value;
    emit(OnFilterByCategory());
  }

  void setState() => emit(OnFilterByCategory());
}

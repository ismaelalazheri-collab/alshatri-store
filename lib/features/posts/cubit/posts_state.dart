part of 'posts_cubit.dart';

sealed class PostsState {
  const PostsState();
}

final class PostsInitial extends PostsState {}

/// Get Post
final class GetPostLoadingState extends PostsState {}

final class GetPostSuccessState extends PostsState {
  final PostModel post;

  GetPostSuccessState({required this.post});
}

final class GetPostErrorState extends PostsState {
  final String error;

  GetPostErrorState({required this.error});
}

/// Add Post
final class AddPostLoadingState extends PostsState {}

final class AddPostSuccessState extends PostsState {}

final class AddPostErrorState extends PostsState {
  final String error;

  AddPostErrorState({required this.error});
}

final class OnFilterByCategory extends PostsState {}

//Update Post
class UpdatePostLoadingState extends PostsState {}

class UpdatePostSuccessState extends PostsState {}

class UpdatePostErrorState extends PostsState {
  final String error;

  UpdatePostErrorState({required this.error});
}

//Delete Post
class DeletePostLoadingState extends PostsState {}

class DeletePostSuccessState extends PostsState {}

class DeletePostErrorState extends PostsState {
  final String error;

  DeletePostErrorState({required this.error});
}

// Like Or UnLiking Post
class LikeOrUnLikingPostLoadingState extends PostsState {}

class LikeOrUnLikingPostSuccessState extends PostsState {}

class LikeOrUnLikingPostErrorState extends PostsState {
  final String error;

  LikeOrUnLikingPostErrorState({required this.error});
}

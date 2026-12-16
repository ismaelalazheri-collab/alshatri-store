import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:building_materials/features/chat/data/chat_repository.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required this.chatRepository,
    required this.auth,
  }) : super(ChatInitial());
  final ChatRepository chatRepository;
  final FirebaseAuth auth;
  late TextEditingController searchController;

  Query<UserModel> getAllChats() {
    return chatRepository.getChats(
      userID: auth.currentUser?.uid ?? '',
      searchText: searchController.text,
    );
  }

    void setState() => emit(OnSearchUser());

}

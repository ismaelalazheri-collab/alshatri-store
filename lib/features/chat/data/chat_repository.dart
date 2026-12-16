import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/helpers/helper_user.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/notifications/device_token_manager.dart';
import 'model/message.dart';
import 'model/product_details_model.dart';

class ChatRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore fireStore;
  final UserHelper userHelper;
  ChatRepository({required this.auth, required this.fireStore, required this.userHelper});

  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  Future<void> addUserDetails(Map<String, dynamic> data, [SetOptions? options]) async {
    await fireStore.collection(usersCollection).doc(auth.currentUser!.uid).set(data, options);
  }

  Stream<QuerySnapshot> getMessages(String userID, String otherUserID) {
    final chatRoomID = _getChatRoomID(userID, otherUserID);

    return fireStore
        .collection(chatsCollection)
        .doc(chatRoomID)
        .collection(messagesCollection)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Query<UserModel> getChats({String? searchText, required String userID}) {
    Query<Map<String, dynamic>> query = fireStore.collection(usersCollection);

    if (!searchText.isEmptyOrNull) {
      query = query
          .where('name', isGreaterThanOrEqualTo: searchText)
          .where(
            'name',
            isLessThan:
                searchText!.substring(0, searchText.length - 1) +
                String.fromCharCode(searchText.codeUnitAt(searchText.length - 1) + 1),
          );
    } else {
      query = query.where('membersIds', arrayContains: userID);
    }

    return query.withConverter<UserModel>(
      fromFirestore: (snapshot, _) => UserModel.fromMap(snapshot.data()!, snapshot.id),
      toFirestore: (post, _) => post.toMap(),
    );
  }

  static Set<String> _initializedChatRooms = {};

  Future<void> sendMessage({
    required String message,
    required String receiverID,
    List<ProductDetailsModel>? productDetails,
  }) async {
    if (_initializedChatRooms.isEmpty) {
      _initializedChatRooms = userHelper.getChatRooms();
    }

    final currentUserID = auth.currentUser!.uid;
    final currentUserName = getIt<UserHelper>().getUsername();
    final timestamp = Timestamp.now();

    final chatRoomID = _getChatRoomID(currentUserID, receiverID);

    if (!_initializedChatRooms.contains(chatRoomID)) {
      await _initializeChatRoom(chatRoomID, currentUserID, receiverID);

      _initializedChatRooms.add(chatRoomID);
      await userHelper.saveChatRoomsCache(_initializedChatRooms);
    }

    final newMessage = Message(
      productDetails: productDetails,
      senderID: currentUserID,
      senderName: currentUserName,
      message: message,
      receiverID: receiverID,
      timestamp: timestamp,
    );

    await fireStore
        .collection(chatsCollection)
        .doc(chatRoomID)
        .collection(messagesCollection)
        .add(newMessage.toMap());
  }

  String _getChatRoomID(String currentUserID, String receiverID) {
    final sortedIDs = [currentUserID, receiverID]..sort();
    return sortedIDs.join('_');
  }

  Future<void> _initializeChatRoom(
    String chatRoomID,
    String currentUserID,
    String receiverID,
  ) async {
    final chatRoomRef = fireStore.collection(chatsCollection).doc(chatRoomID);

    final chatRoomDoc = await chatRoomRef.get();

    if (!chatRoomDoc.exists) {
      await Future.wait([
        fireStore.collection(usersCollection).doc(receiverID).update({
          'membersIds': FieldValue.arrayUnion([currentUserID]),
        }),
        fireStore.collection(usersCollection).doc(currentUserID).update({
          'membersIds': FieldValue.arrayUnion([receiverID]),
        }),
      ]);
    }
  }

  Future<void> saveUserFcmToken() async {
    if (auth.currentUser != null && auth.currentUser?.isAnonymous == false) {
      final fcmToken = await DeviceTokenManager.getDeviceFcmToken();
      if (!fcmToken.isEmptyOrNull) {
        await fireStore.collection(usersCollection).doc(auth.currentUser?.uid).update({
          'mtoken': fcmToken,
        });
        await userHelper.cacheUserFcmToken(fcmToken!);
      }
    }
  }

  Future<void> updateUserDetails(Map<String, dynamic> data, [SetOptions? options]) async {
    if (auth.currentUser != null && auth.currentUser?.isAnonymous == false) {
      await fireStore.collection(usersCollection).doc(auth.currentUser!.uid).update(data);
    }
  }

  Future<void> deleteAllChatsForUser(String userId) async {
    try {
      // Get all chat rooms where this user is a participant
      final userDoc = await fireStore.collection(usersCollection).doc(userId).get();
      final membersIds = (userDoc.data()?['membersIds'] as List<dynamic>?)?.cast<String>() ?? [];

      // Delete each chat room and its messages
      for (final otherUserId in membersIds) {
        await deleteChatBetweenUsers(userId, otherUserId);
      }

      // Clear the user's membersIds list
      await fireStore.collection(usersCollection).doc(userId).update({
        'membersIds': FieldValue.delete(),
      });
    } catch (e) {
      throw Exception('Failed to delete chats: $e');
    }
  }

  Future<void> deleteChatBetweenUsers(String user1Id, String user2Id) async {
    try {
      final chatRoomId = _getChatRoomID(user1Id, user2Id);

      // Delete all messages in the chat room
      await _deleteAllMessagesInChatRoom(chatRoomId);

      // Delete the chat room document itself
      await fireStore.collection(chatsCollection).doc(chatRoomId).delete();

      // Remove users from each other's membersIds
      await removeUsersMembersIds(user1Id, user2Id);

      // Update the initializedChatRooms cache if needed
      if (_initializedChatRooms.contains(chatRoomId)) {
        _initializedChatRooms.remove(chatRoomId);
        await userHelper.saveChatRoomsCache(_initializedChatRooms);
      }
    } catch (e) {
      throw Exception('Failed to delete chat between users: $e');
    }
  }

  Future<void> removeUsersMembersIds(String user1Id, String user2Id) async {
    try {
      await Future.wait([
        fireStore.collection(usersCollection).doc(user1Id).update({
          'membersIds': FieldValue.arrayRemove([user2Id]),
        }),
        fireStore.collection(usersCollection).doc(user2Id).update({
          'membersIds': FieldValue.arrayRemove([user1Id]),
        }),
      ]);
    } catch (e) {
      logger.e('Failed to delete chat between users: $e');
    }
  }

  Future<void> _deleteAllMessagesInChatRoom(String chatRoomId) async {
    // Get all messages in the chat room
    final messagesSnapshot = await fireStore
        .collection(chatsCollection)
        .doc(chatRoomId)
        .collection(messagesCollection)
        .get();

    // Delete them in batches (Firestore limits batch size to 500)
    final batch = fireStore.batch();
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}

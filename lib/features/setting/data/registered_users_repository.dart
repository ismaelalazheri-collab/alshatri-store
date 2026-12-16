import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/error_messages_constants.dart';
import '../../../core/networking/firebase_collections.dart';
import '../../../core/networking/network_info.dart';
import '../../../core/networking/type_response.dart';
import '../../auth/data/models/user_model.dart';

/// الأحدث أولاً؛ من بلا [UserModel.createAt] في الأسفل ثم ترتيب أبجدي بالاسم.
int _compareRegisteredUsersByCreateAt(UserModel a, UserModel b) {
  final aHas = a.createAt != null;
  final bHas = b.createAt != null;
  if (aHas && !bHas) return -1;
  if (!aHas && bHas) return 1;
  if (aHas && bHas) {
    final byDate = b.createAt!.compareTo(a.createAt!);
    if (byDate != 0) return byDate;
  }
  final an = a.name.isNotEmpty ? a.name : a.email;
  final bn = b.name.isNotEmpty ? b.name : b.email;
  return an.compareTo(bn);
}

abstract class BaseRegisteredUsersRepository {
  Future<Response<String, List<UserModel>>> getAllRegisteredUsers();
}

class RegisteredUsersRepositoryImpl implements BaseRegisteredUsersRepository {
  RegisteredUsersRepositoryImpl({
    required this.fireStore,
    required this.networkInfo,
  });

  final FirebaseFirestore fireStore;
  final NetworkInfo networkInfo;

  static const String _usersCollection = FirebaseCollections.users;

  @override
  Future<Response<String, List<UserModel>>> getAllRegisteredUsers() async {
    try {
      if (!await networkInfo.isConnected) {
        return Failure(ErrorMessages.noInternetError);
      }
      final snapshot = await fireStore.collection(_usersCollection).get();
      final users = <UserModel>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        users.add(UserModel.fromMap(data, doc.id));
      }
      users.sort(_compareRegisteredUsersByCreateAt);
      return Success(users);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}

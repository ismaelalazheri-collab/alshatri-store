import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserAccountTypes {
  manager(title: 'مدير'),
  client(title: 'عميل'),
  empty(title: 'لاشيء');

  final String title;

  const UserAccountTypes({required this.title});
}

class UserModel {
  final String? id;
  final String? phoneNumber;
  final String? profileImage;
  final String email;
  final String name;
  final String isOnline;
  final String? mtoken;

  final UserAccountTypes accountType;

  final DateTime? createAt;

  UserModel({
    this.id,
    required this.email,
    required this.name,
    required this.phoneNumber,
    required this.accountType,
    required this.profileImage,
    this.isOnline = 'false',
    this.mtoken,
    this.createAt,
  });

  Map<String, dynamic> toMap() {
    final data = {
      'accountType': accountType.name,
    };
    if (!profileImage.isEmptyOrNull) {
      data['profileImage'] = profileImage!;
    }
    if (!phoneNumber.isEmptyOrNull) {
      data['phoneNumber'] = phoneNumber!;
    }
    if (!name.isEmptyOrNull) {
      data['name'] = name;
    }
    data['isOnline'] = isOnline;
    return data;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final rawType = map['accountType'] as String?;
    UserAccountTypes accountType;
    if (rawType != null) {
      try {
        accountType = UserAccountTypes.values.byName(rawType);
      } catch (_) {
        accountType = UserAccountTypes.client;
      }
    } else {
      accountType = UserAccountTypes.empty;
    }

    final createAtRaw = map['createAt'];
    DateTime? createAt;
    if (createAtRaw is Timestamp) {
      createAt = createAtRaw.toDate();
    }

    return UserModel(
      id: id,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String?,
      isOnline: map['isOnline']?.toString() ?? 'false',
      mtoken: map['mtoken'] as String?,
      profileImage: map['profileImage'] as String?,
      accountType: accountType,
      createAt: createAt,
    );
  }
}

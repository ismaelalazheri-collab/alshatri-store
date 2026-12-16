import 'package:building_materials/features/auth/data/models/user_model.dart';

class ProfileModel {
  final String? id;
  final String name;
  final String email;
  final String? profileImage;
  final UserAccountTypes accountType;
  final String? phoneNumber;
  ProfileModel({
    this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.profileImage,
    required this.accountType,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'accountType': accountType.name,
    };
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map, String id) {
    return ProfileModel(
      id: id,
      name: map['name'] as String,
      email: map['email'] as String,
      phoneNumber: map['phoneNumber'].toString().startsWith('-') || map['phoneNumber'] == null
          ? null
          : map['phoneNumber'] as String,
      profileImage: map['profileImage'],
      accountType: UserAccountTypes.values.byName(map['accountType']),
    );
  }

  ProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? profileImage,
    UserAccountTypes? accountType,
    String? gender,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      accountType: accountType ?? this.accountType,
    );
  }
}

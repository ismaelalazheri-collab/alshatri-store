import 'dart:convert';

class NotificationModel {
  final String profileImage;
  final String isOnline;
  final String mtoken;// user FCM Token
  final String uid;
  final String name;
  NotificationModel({
    required this.profileImage,
    required this.isOnline,
    required this.mtoken,
    required this.uid,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'profileImage': profileImage,
      'isOnline': isOnline,
      'mtoken': mtoken,
      'uid': uid,
      'name': name,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      profileImage: map['profileImage'] as String,
      isOnline: map['isOnline'] as String,
      mtoken: map['mtoken'] as String,
      uid: map['uid'] as String,
      name: map['name'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromJson(String source) =>
      NotificationModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

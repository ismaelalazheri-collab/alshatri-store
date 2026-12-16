import 'package:building_materials/features/category/data/category_model.dart';

class PostModel {
  final String? id;
  final int likes;
  final String? imageUrl;
  final String description;
  final DateTime timestamp;
  final CategoryModel category;
  final List<String> likedBy;
  final String userId;
  final String username;
  final String userImage;

  PostModel({
    this.imageUrl,
    this.likes = 0,
    this.id,
    required this.userId,
    required this.category,
    this.likedBy = const [],
    required this.description,
    required this.timestamp,
    required this.username,
    required this.userImage,
  });

  Map<String, dynamic> toMap() {
    final data = {
      'likes': likes,
      'userId': userId,
      'likedBy': likedBy,
      'description': description,
      'category': category.toMap(),
      'username': username,
      'userImage': userImage,
      'timestamp': timestamp.toIso8601String(),
    };

    if (imageUrl != null) {
      data['imageUrl'] = imageUrl ?? '';
    }

    return data;
  }

  factory PostModel.fromMap(Map<String, dynamic> json, String id) {
    return PostModel(
      id: id,
      likedBy: json['likedBy'].cast<String>(),
      likes: json['likes'],
      userId: json['userId'],
      imageUrl: json['imageUrl'],
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
      category: CategoryModel.fromMap(json['category']),
      username: json['username'],
      userImage: json['userImage'],
    );
  }

  PostModel copyWith({
    String? id,
    int? likes,
    String? userId,
    String? imageUrl,
    String? description,
    DateTime? timestamp,
    CategoryModel? category,
    List<String>? likedBy,
    String? username,
    String? userImage,
  }) {
    return PostModel(
      id: id ?? this.id,
      likes: likes ?? this.likes,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      likedBy: likedBy ?? this.likedBy,
      username: username ?? this.username,
      userImage: userImage ?? this.userImage,
    );
  }
}

class LikesUsers {
  final String userId;
  final String username;
  final String image;
  LikesUsers({required this.userId, required this.username, required this.image});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'userId': userId, 'username': username, 'image': image};
  }

  factory LikesUsers.fromMap(Map<String, dynamic> map) {
    return LikesUsers(
      userId: map['userId'] as String,
      username: map['username'] as String,
      image: map['image'] as String,
    );
  }
}

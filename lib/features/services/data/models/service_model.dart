import 'work_type.dart';

class ServiceModel {
  final String? id;
  final String userId;
  final String username;
  final String userImage;
  final String title;
  final String description;
  final List<String> images;
  final String phoneNumber;
  final WorkType workType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final int order;

  const ServiceModel({
    this.id,
    required this.userId,
    required this.username,
    required this.userImage,
    required this.title,
    required this.description,
    required this.images,
    required this.phoneNumber,
    required this.workType,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    this.order = 1,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'username': username,
      'userImage': userImage,
      'title': title,
      'description': description,
      'images': images,
      'phoneNumber': phoneNumber,
      'workType': workType.firestoreValue,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'order': order,
    };
  }

  factory ServiceModel.fromMap(Map<String, dynamic> json, String id) {
    final rawImages = json['images'];
    final images = rawImages is List ? rawImages.map((e) => e.toString()).toList() : <String>[];

    return ServiceModel(
      id: id,
      userId: (json['userId'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      userImage: (json['userImage'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      images: images,
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      workType: WorkTypeX.fromFirestoreValue((json['workType'] ?? 'OTHER').toString()),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ?? DateTime.now(),
      isActive: (json['isActive'] as bool?) ?? true,
      order: (json['order'] as num?)?.toInt() ?? 1,
    );
  }

  ServiceModel copyWith({
    String? id,
    String? userId,
    String? username,
    String? userImage,
    String? title,
    String? description,
    List<String>? images,
    String? phoneNumber,
    WorkType? workType,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    int? order,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userImage: userImage ?? this.userImage,
      title: title ?? this.title,
      description: description ?? this.description,
      images: images ?? this.images,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      workType: workType ?? this.workType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      order: order ?? this.order,
    );
  }
}


import 'package:building_materials/core/constants/assets_constants.dart';

class CategoryModel {
  String id;
  final String name;
  final String image;
  final String? parentCategoryId;
  final int order;
  final String ownerId;
  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    this.parentCategoryId,
    this.order = 1,
    required this.ownerId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'parentCategoryId': parentCategoryId,
      'order': order,
      'ownerId': ownerId,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return CategoryModel(
      id: docId ?? (map['id'] as String? ?? ''),
      name: map['name'] as String,
      image: map['image'] as String,
      parentCategoryId: map['parentCategoryId'] as String?,
      order: map['order'] as int? ?? 1,
      ownerId: map['ownerId'] as String? ?? '',
    );
  }
  factory CategoryModel.empty() {
    return CategoryModel(
      id: '',
      name: '',
      image: '',
      parentCategoryId: null,
      order: 1,
      ownerId: '',
    );
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? image,
    String? parentCategoryId,
    int? order,
    String? ownerId,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      order: order ?? this.order,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  bool hasParent() {
    return parentCategoryId != null && parentCategoryId!.isNotEmpty;
  }
}

List<CategoryModel> categoryModel = [
  CategoryModel(id: '1', name: 'أدوات الحدادة', image: ImagesConstants.introduction1, ownerId: ''),
  CategoryModel(id: '2', name: 'أدوات الطلاء', image: ImagesConstants.introduction1, ownerId: ''),
  CategoryModel(id: '3', name: 'أدوات القصارة', image: ImagesConstants.introduction1, ownerId: ''),
  CategoryModel(id: '4', name: 'أدوات التبليط', image: ImagesConstants.introduction1, ownerId: ''),
  CategoryModel(
    id: '5',
    name: 'أدوات التقطيع المنزلي',
    image: ImagesConstants.introduction1,
    ownerId: '',
  ),
  CategoryModel(
    id: '6',
    name: 'الأدوات الكهربائية',
    image: ImagesConstants.introduction1,
    ownerId: '',
  ),
  CategoryModel(
    id: '7',
    name: 'أدوات الحدائق الخارجية',
    image: ImagesConstants.introduction1,
    ownerId: '',
  ),
  CategoryModel(
    id: '8',
    name: 'أدوات الألمنيوم',
    image: ImagesConstants.introduction1,
    ownerId: '',
  ),
];

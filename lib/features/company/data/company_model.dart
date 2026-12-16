class CompanyModel {
  String id;
  final String name;
  final String image;
  final int order;
  final String ownerId;

  CompanyModel({
    required this.id,
    required this.name,
    required this.image,
    this.order = 0,
    required this.ownerId,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'image': image, 'ownerId': ownerId, 'order': order};
  }

  factory CompanyModel.fromMap(Map<String, dynamic> map, String id) {
    return CompanyModel(
      id: id,
      name: map['name'] as String,
      image: map['image'] as String,
      ownerId: map['ownerId'] as String? ?? '',
      order: map['order'] as int? ?? 0,
    );
  }

  factory CompanyModel.empty() {
    return CompanyModel(id: '', name: '', image: '', ownerId: '', order: 0);
  }

  CompanyModel copyWith({String? id, String? name, String? image, String? ownerId, int? order}) {
    return CompanyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      ownerId: ownerId ?? this.ownerId,
      order: order ?? this.order,
    );
  }
}

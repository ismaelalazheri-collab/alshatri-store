import 'package:uuid/uuid.dart';

class SubToolModel {
  final String? id;
  final String name;
  final double price;
  final String description;
  final int quantity;

  SubToolModel({
    this.id,
    required this.name,
    required this.price,
    this.description = '',
    this.quantity = 0,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id ?? const Uuid().v1(),
      'name': name,
      'price': price,
      'description': description,
      'quantity': quantity,
    };
  }

  factory SubToolModel.fromMap(Map<String, dynamic> map) {
    return SubToolModel(
      id: map['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: map['name'] as String,
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] as num).toDouble(),
      description: map['description'] as String? ?? '',
      quantity: map['quantity'] as int? ?? 0,
    );
  }

  factory SubToolModel.empty() {
    return SubToolModel(id: null, name: '', price: 0.0, description: '', quantity: 0);
  }

  SubToolModel copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    int? quantity,
  }) {
    return SubToolModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
    );
  }
}

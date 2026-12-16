import 'dart:convert';

class ProductDetailsModel {
  final String? id;
  final String productName;
  final String productPrice;
  final String location;
  final String productImage;
  final String currency;
  final String productType;

  const ProductDetailsModel({
    this.id,
    required this.productName,
    required this.productPrice,
    required this.location,
    required this.productImage,
    required this.currency,
    required this.productType,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productName': productName,
      'productPrice': productPrice,
      'location': location,
      'productImage': productImage,
      'currency': currency,
      'productType': productType,
    };
  }

  factory ProductDetailsModel.fromMap(Map<String, dynamic> map) {
    return ProductDetailsModel(
      id: map['id'] != null ? map['id'] as String : null,
      productName: map['productName'] as String,
      productPrice: map['productPrice'] as String,
      location: map['location'] as String,
      productImage: map['productImage'] as String,
      currency: map['currency'] as String,
      productType: map['productType'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductDetailsModel.fromJson(String source) =>
      ProductDetailsModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

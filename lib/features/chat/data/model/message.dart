import 'package:cloud_firestore/cloud_firestore.dart';

import 'product_details_model.dart';

class Message {
  final String senderID;
  final String senderName;
  final String message;
  final String receiverID;
  final Timestamp timestamp;

    final List<ProductDetailsModel>? productDetails;


  Message(
      {required this.senderID,
      required this.senderName,
      required this.message,
      required this.productDetails,
      required this.receiverID,
      required this.timestamp});
  Map<String, dynamic> toMap() {
    return {
      'senderID': senderID,
      'senderName': senderName,
      'message': message,
      'receiverID': receiverID,
      'timestamp': timestamp,
      'productDetails': productDetails?.map((e) => e.toMap()).toList(),
    };
  }
}

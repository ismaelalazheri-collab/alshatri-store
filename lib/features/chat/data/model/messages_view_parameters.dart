
import 'product_details_model.dart';

class MessagesViewParameters {
  final String receivedUserName;
  final String receivedUserID;
  final String receivedMToken;
  final String ?receivedUserprofileImage;
  final String active;
    final ProductDetailsModel? productDetailsModel;

  MessagesViewParameters({
    required this.receivedUserName,
    required this.productDetailsModel,
    required this.receivedUserID,
    required this.receivedMToken,
    required this.receivedUserprofileImage,
    required this.active,
  });
}

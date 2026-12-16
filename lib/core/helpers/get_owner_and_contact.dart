import 'package:building_materials/app.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/router/routes_constants.dart';
import 'package:building_materials/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../features/chat/data/model/messages_view_parameters.dart';
import '../../features/chat/data/model/product_details_model.dart';
import '../constants/error_messages_constants.dart';
import '../networking/firebase_collections.dart';
import '../networking/network_info.dart';
import '../services/services_locator.dart';
import '../widgets/custom_toast.dart';

class ChattingWithOwnerProduct {
  final String userId;
  final BuildContext context;
  final List<ProductDetailsModel>? productDetailsModel;
  ChattingWithOwnerProduct({required this.userId, required this.context, this.productDetailsModel});
  Future<void> chattingWithOwner() async {
    try {
      navigatorKey.currentContext!.showLoading();
      final fireStore = getIt.get<FirebaseFirestore>();

      final getOwner = await fireStore.collection(FirebaseCollections.users).doc(userId).get();
      if (!getOwner.exists) {
        navigatorKey.currentContext!.hideLoading();

        CustomToast.showErrorToast('owner not found');
      }
      navigatorKey.currentContext!.hideLoading();

      final user = UserModel.fromMap(getOwner.data()!, getOwner.id);

      if (userId == getIt<FirebaseAuth>().currentUser!.uid) {
        CustomToast.showErrorToast('يبدو انك المالك للمنتج');
      } else if (context.mounted) {
        Navigator.pushNamed(
          context,
          AppRoutesConstants.messagesView,
          arguments: MessagesViewParameters(
            productDetailsModel: productDetailsModel?.first,
            receivedUserName: user.name,
            receivedUserID: user.id.validate(),
            receivedMToken: user.mtoken.validate(),
            receivedUserprofileImage: user.profileImage,
            active: user.isOnline,
          ),
        );
      }
    } catch (e) {
      if (await getIt.get<NetworkInfo>().isConnected == false) {
        navigatorKey.currentContext!.hideLoading();

        CustomToast.showErrorToast(ErrorMessages.noInternetError);
      } else {
        navigatorKey.currentContext!.hideLoading();

        CustomToast.showErrorToast(e.toString());
      }
    }
  }
}

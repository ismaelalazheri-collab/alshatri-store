import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../../features/chat/data/chat_repository.dart';
import '../services_locator.dart';

class DeviceTokenManager {
  static Future<String?> getDeviceFcmToken() async {
    final token = await getIt.get<FirebaseMessaging>().getToken();
    debugPrint(token.toString());

    return token;
  }

  static StreamSubscription<String> onRefreshDeviceTokenListener() {
    return getIt.get<FirebaseMessaging>().onTokenRefresh.listen((String fcmToken) {
      getIt.get<ChatRepository>().saveUserFcmToken();
    });
  }

  static void refreshDeviceToken() {
    getIt.get<ChatRepository>().saveUserFcmToken();
  }

  static void disposeListenerRefreshDeviceToken() => onRefreshDeviceTokenListener().cancel();
}

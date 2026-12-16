import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:building_materials/core/constants/error_messages_constants.dart';
import 'package:building_materials/core/constants/fcm_topics.dart';
import 'package:building_materials/core/services/services_locator.dart';

import '../../helpers/access_token.dart';
import '../../networking/dio_factory.dart';
import '../../networking/network_info.dart';

class NotificationService extends ChangeNotifier {
  static const String projectName = 'building-equipment'; //Project ID

  static const String _urlEndPoint =
      "https://fcm.googleapis.com/v1/projects/$projectName/messages:send";
  Future<void> sendPushMessage(
    String receiverMToken,
    String senderMToken,
    String message,
    String senderName,
    String senderID,
    String? senderUserprofileImage,
  ) async {
    if (await getIt<NetworkInfo>().isConnected) {
      AccessToken accessToken = AccessToken();
      String serverKeyAuthorization = await accessToken.getAccessToken();

      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKeyAuthorization'
      };
      var data = json.encode({
        "message": {
          "token": receiverMToken,
          "notification": {"body": message, "title": senderName},
          "apns": {
            "headers": {
              "apns-priority": "10",
            },
            "payload": {
              "aps": {
                "sound": "default"
              },
            },
          },
          "android": {
            "notification": {
              "notification_priority": "PRIORITY_MAX",
              "sound": "default",
              "image": senderUserprofileImage,
              "icon": '@drawable/ic_launcher',
              "color": '#01417E',
            }
          },
          'data': {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            "image_url": senderUserprofileImage, // show image for IOS
            'name': senderName,
            'type': 'chat',
            'uid': senderID,
            'mtoken': senderMToken,
            'isOnline': "true",
            'profileImage': senderUserprofileImage
          }
        }
      });

      Dio dio = DioFactory.getDio();
      await dio.request(
        _urlEndPoint,
        options: Options(
          method: 'POST',
          headers: headers,
        ),
        data: data,
      );
    } else {
      throw const SocketException(ErrorMessages.noInternetError);
    }
  }

  Future<void> sendOrderNotification({
    required String receiverMToken,
    required String message,
    required String title,
    String? orderId,
  }) async {
    if (await getIt<NetworkInfo>().isConnected) {
      AccessToken accessToken = AccessToken();
      String serverKeyAuthorization = await accessToken.getAccessToken();

      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKeyAuthorization'
      };
      var data = json.encode({
        "message": {
          "token": receiverMToken,
          "notification": {"body": message, "title": title},
          "apns": {
            "headers": {
              "apns-priority": "10",
            },
            "payload": {
              "aps": {
                "sound": "default"
              },
            },
          },
          "android": {
            "notification": {
              "notification_priority": "PRIORITY_MAX",
              "sound": "default",
              "icon": '@drawable/ic_launcher',
              "color": '#01417E',
            }
          },
          'data': {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            'type': 'order',
            if (orderId != null) 'orderId': orderId,
          }
        }
      });

      Dio dio = DioFactory.getDio();
      await dio.request(
        _urlEndPoint,
        options: Options(
          method: 'POST',
          headers: headers,
        ),
        data: data,
      );
    } else {
      throw const SocketException(ErrorMessages.noInternetError);
    }
  }

  /// إرسال إشعار عرض جديد لجميع المشتركين في قناة العروض (FCM Topic)
  /// يُستدعى عند إضافة عرض جديد من المدير
  Future<void> sendOfferNotificationToTopic({
    required String title,
    required String body,
    String? postId,
  }) async {
    if (!await getIt<NetworkInfo>().isConnected) {
      throw const SocketException(ErrorMessages.noInternetError);
    }
    final AccessToken accessToken = AccessToken();
    final String serverKeyAuthorization = await accessToken.getAccessToken();

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $serverKeyAuthorization',
    };
    final data = json.encode({
      'message': {
        'topic': FcmTopics.offers,
        'notification': {'title': title, 'body': body},
        'apns': {
          'headers': {'apns-priority': '10'},
          'payload': {'aps': {'sound': 'default'}},
        },
        'android': {
          'notification': {
            'notification_priority': 'PRIORITY_MAX',
            'sound': 'default',
            'icon': '@drawable/ic_launcher',
            'color': '#01417E',
          },
        },
        'data': {
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          'type': 'offer',
          if (postId != null) 'postId': postId,
        },
      },
    });

    final dio = DioFactory.getDio();
    await dio.request(
      _urlEndPoint,
      options: Options(method: 'POST', headers: headers),
      data: data,
    );
  }
}

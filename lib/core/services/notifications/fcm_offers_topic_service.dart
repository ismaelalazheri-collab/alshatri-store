import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../constants/fcm_topics.dart';

/// خدمة إدارة الاشتراك في قناة العروض (FCM Topic)
/// تُستخدم لاشتراك جميع العملاء في قناة واحدة لاستقبال إشعارات العروض الجديدة
class FcmOffersTopicService {
  FcmOffersTopicService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  /// اشتراك الجهاز الحالي في قناة العروض
  /// يُستدعى بعد تسجيل الدخول أو عند فتح التطبيق للمستخدم المسجل
  Future<void> subscribeToOffersTopic() async {
    try {
      await _messaging.subscribeToTopic(FcmTopics.offers);
      log('FCM: Subscribed to topic "${FcmTopics.offers}"');
    } catch (e, st) {
      log('FCM: Failed to subscribe to offers topic', error: e, stackTrace: st);
    }
  }

  /// إلغاء اشتراك الجهاز من قناة العروض
  /// يُستدعى عند تسجيل الخروج
  Future<void> unsubscribeFromOffersTopic() async {
    try {
      await _messaging.unsubscribeFromTopic(FcmTopics.offers);
      log('FCM: Unsubscribed from topic "${FcmTopics.offers}"');
    } catch (e, st) {
      log('FCM: Failed to unsubscribe from offers topic', error: e, stackTrace: st);
    }
  }
}

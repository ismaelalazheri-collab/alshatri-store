import 'dart:convert';

import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../helpers/helper_user.dart';
import '../services_locator.dart';
import 'fcm_offers_topic_service.dart';
import 'local_notification_service.dart';

enum PermissionsFirebaseMessaging { enabled, disabled, empty }

enum AuthorizationStatusFirebaseMessaging { initialized, denied }

class FirebaseMessagingService {
  final bool isMounted;
  final UserHelper userHelper;
  final HomeCubit homeCubit;

  FirebaseMessagingService({
    required this.isMounted,
    required this.homeCubit,
    required this.userHelper,
  });

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  late final LocalNotificationService _localNotificationService = LocalNotificationService(
    userHelper: userHelper,
    homeCubit: homeCubit,
  );

  Future<void> initialize() async {
    try {
      // Configure Firebase messaging permissions
      final settings = await requestFirebaseMessagingPermission(_firebaseMessaging);

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Initialize local notifications
        await _localNotificationService.initLocalNotification();
        // اشتراك في قناة العروض لاستقبال إشعارات العروض الجديدة
        await getIt<FcmOffersTopicService>().subscribeToOffersTopic();
        // Get any messages which caused the application to open from a terminated state.
        RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
        if (initialMessage != null && isMounted) {
          navigateToNotificationsView(initialMessage.data);
        }
        // Also handle any interaction when the app is in the background state.
        FirebaseMessaging.onMessage.listen(
          (RemoteMessage message) => _localNotificationService.showLocalNotification(
            NotificationParameters(
              title: message.notification?.title ?? '',
              body: message.notification?.body ?? '',
              data: message.data,
            ),
          ),
        );
        // Handle incoming messages when the app is in the foreground state.
        FirebaseMessaging.onMessageOpenedApp.listen(
          (RemoteMessage message) => navigateToNotificationsView(message.data),
        );
      }
    } catch (e) {
      throw Exception('Error initializing Firebase Messaging: $e');
    }
  }

  /// توجيه المستخدم حسب نوع الإشعار (عروض / محادثة / طلب)
  void navigateToNotificationsView(Map<String, dynamic> message) {
    final payload = jsonEncode(message);
    goToNotificationView(payload);
  }

  static Future<NotificationSettings> requestFirebaseMessagingPermission(
    FirebaseMessaging firebaseMessaging,
  ) async {
    NotificationSettings settings = await firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings;
  }
}

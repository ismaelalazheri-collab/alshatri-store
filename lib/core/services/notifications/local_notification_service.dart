import 'dart:convert';

import 'package:building_materials/app.dart';
import 'package:building_materials/core/services/notifications/notification_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../features/chat/data/model/messages_view_parameters.dart';
import '../../../features/home/cubit/home_cubit.dart';
import '../../helpers/helper_user.dart';
import '../../router/routes_constants.dart';
import '../../theme/app_colors.dart';
import 'android_notification_channel.dart';

class LocalNotificationService {
  final UserHelper userHelper;
  final HomeCubit homeCubit;
  LocalNotificationService({required this.userHelper, required this.homeCubit});
  static const String iconLauncher = '@drawable/ic_launcher';
  static const nameSoundNotificationFile = 'notification_sound.wav';
  static final _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  Future<void> initLocalNotification() async {
    // Initialize android channel
    await AndroidNotificationsChannel.setupAndroidChannel(
      _flutterLocalNotificationsPlugin,
      nameSoundNotificationFile.split('.').first,
    );

    final bool? grantedNotificationPermission = await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final bool? iosGrantedNotificationPermission = await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    if (grantedNotificationPermission == true || iosGrantedNotificationPermission == true) {
      const initSettingsAndroid = AndroidInitializationSettings(iconLauncher);
      const initSettingsIOS = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      const initSettings = InitializationSettings(
        android: initSettingsAndroid,
        iOS: initSettingsIOS,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initSettings,
        // On click notification when application is in background
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
        // On click notification when application is in foreground
        onDidReceiveNotificationResponse: onClickNotification,
      );
      await onLaunchNotification();
    }
  }

  void onClickNotification(NotificationResponse response) {
    if (response.payload == null) return;

    goToNotificationView(response.payload!);
  }

  void showLocalNotification(NotificationParameters notificationParameters) async {
    final String? type = notificationParameters.data['type'] as String?;
    final bool isOrderNotification = type == 'order';
    final bool isOfferNotification = type == 'offer';

    AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      AndroidNotificationsChannel.channelId,
      AndroidNotificationsChannel.channelName,
      color: AppColors.kPrimaryColor,
      priority: Priority.high,
      importance: Importance.max,
      playSound: true,
      icon: iconLauncher,
      sound: RawResourceAndroidNotificationSound(nameSoundNotificationFile.split('.').first),
      channelDescription: AndroidNotificationsChannel.channelDescription,
    );

    NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: const DarwinNotificationDetails(
        presentSound: true,
        presentAlert: true,
        presentBadge: true,
        sound: nameSoundNotificationFile,
      ),
    );

    final bool isAllowShowNotifications = userHelper.getNotificationState();
    final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (isOrderNotification && isAllowShowNotifications) {
      await _flutterLocalNotificationsPlugin.show(
        notificationId,
        notificationParameters.title,
        notificationParameters.body,
        platformChannelSpecifics,
      );
    } else if (isOfferNotification && isAllowShowNotifications) {
      await _flutterLocalNotificationsPlugin.show(
        notificationId,
        notificationParameters.title,
        notificationParameters.body,
        platformChannelSpecifics,
        payload: jsonEncode(notificationParameters.data),
      );
    } else if (!isOrderNotification && !isOfferNotification) {
      final notificationMode = NotificationModel.fromMap(notificationParameters.data);
      if (isAllowShowNotifications && isUserOutsideRoom(notificationMode.uid)) {
        await _flutterLocalNotificationsPlugin.show(
          notificationId,
          notificationParameters.title,
          notificationParameters.body,
          platformChannelSpecifics,
          payload: notificationMode.toJson(),
        );
      }
    }
  }

  bool isUserOutsideRoom(String userId) => homeCubit.lastRoomEntered != userId;

  Future<void> onLaunchNotification() async {
    // Set up callbacks to handle notification clicks when app is terminated or launched
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await _flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

    if (notificationAppLaunchDetails?.didNotificationLaunchApp == true) {
      debugPrint('------------------------------ onLaunchNotification ------------------------');
      final payload = notificationAppLaunchDetails?.notificationResponse?.payload ?? '{}';
      goToNotificationView(payload);
    }
  }
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  debugPrint('------------------------------ notificationTapBackground ------------------------');
  if (notificationResponse.payload == null) return;
  // I am not need this function now but i will use it in the future to navigate to notification view
  // Because i am using firebase messaging to handle notification when app is in background state

  goToNotificationView(notificationResponse.payload!);
}

class NotificationParameters {
  final String title;
  final String body;
  final Map<String, dynamic> data;

  NotificationParameters({required this.title, required this.body, required this.data});
}

void goToNotificationView(String? payload) {
  if (payload == null || navigatorKey.currentContext == null) return;
  try {
    final Map<String, dynamic> data = jsonDecode(payload) as Map<String, dynamic>;
    final String? type = data['type'] as String?;
    if (type == 'offer') {
      Navigator.pushNamed(navigatorKey.currentContext!, AppRoutesConstants.postsView);
      return;
    }
    final notificationMode = NotificationModel.fromMap(data);
    if (navigatorKey.currentContext!.read<HomeCubit>().lastRoomEntered != notificationMode.uid) {
      Navigator.pushNamed(
        navigatorKey.currentContext!,
        AppRoutesConstants.messagesView,
        arguments: MessagesViewParameters(
          productDetailsModel: null,
          receivedUserName: notificationMode.name,
          receivedUserID: notificationMode.uid,
          receivedMToken: notificationMode.mtoken,
          receivedUserprofileImage: notificationMode.profileImage,
          active: notificationMode.isOnline,
        ),
      );
    }
  } catch (_) {}
}

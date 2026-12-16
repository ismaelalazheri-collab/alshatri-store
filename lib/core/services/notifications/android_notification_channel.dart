import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../theme/app_colors.dart';

class AndroidNotificationsChannel {
  static const String channelId = 'com.app.building_materials';
  static const String channelName = 'building_materials';
  static const String channelDescription = 'building_materials';

  static Future<void> setupAndroidChannel(
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
      [String? nameSoundNotificationFile]) async {
    if (!kIsWeb) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              channelId,
              channelName,
              description: channelDescription,
              importance: Importance.high,
              playSound: true,
              ledColor: AppColors.kPrimaryColor,
              audioAttributesUsage: AudioAttributesUsage.media,
              vibrationPattern: null,
              sound: nameSoundNotificationFile != null
                  ? RawResourceAndroidNotificationSound(nameSoundNotificationFile)
                  : null,
              showBadge: true,
            ),
          );
    }
  }
}

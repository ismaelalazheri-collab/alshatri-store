import 'package:building_materials/firebase_options.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app.dart';
import 'core/constants/default_settings.dart';
import 'core/helpers/helper_shared_preferences.dart';
import 'core/services/notifications/fcm_offers_topic_service.dart';
import 'core/services/services_locator.dart';
import 'core/utils/bloc_observer.dart';

Future<void> main() async {
  Bloc.observer = AppBlocObserver();
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  //Request notification permission
  late final message = FirebaseMessaging.instance;
  await message.requestPermission(provisional: true);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize ScreenUtil for fix bug when app in release mode
  await ScreenUtil.ensureScreenSize();
  await HelperSharedPreferences.getInstance();
  await initServiceLocator();

  try {
    await getIt<FcmOffersTopicService>().subscribeToOffersTopic();
  } catch (_) {}

  FlutterNativeSplash.remove();
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    DevicePreview(
      enabled: DefaultSettings.isDevicePreviewEnabled,
      builder: (context) => const BuildingMaterials(),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

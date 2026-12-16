import 'dart:io';

import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/networking/dio_factory.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saver_gallery/saver_gallery.dart';

import '../../../core/constants/default_settings.dart';

class DownloadImageHelper {
  Future<void> downloadImageFromFirebase(Reference ref, String url) async {
    final storageRef = FirebaseStorage.instance.refFromURL(url);

    final imageName = "${storageRef.name}.png";

    final response = await DioFactory.getDio().get(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    await SaverGallery.saveImage(
      Uint8List.fromList(response.data),
      quality: 60,
      fileName: imageName,
      androidRelativePath: "Pictures/appName/${DefaultSettings.appName}",
      skipIfExists: true,
    );
  }

  Future<bool> checkAndRequestPermissions({required bool skipIfExists}) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return false; // Only Android and iOS platforms are supported
    }

    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = deviceInfo.version.sdkInt;

      if (skipIfExists) {
        // Read permission is required to check if the file already exists
        return sdkInt >= 33
            ? await Permission.photos.request().isGranted
            : await Permission.storage.request().isGranted;
      } else {
        // No read permission required for Android SDK 29 and above
        return sdkInt >= 29 ? true : await Permission.storage.request().isGranted;
      }
    } else if (Platform.isIOS) {
      // iOS permission for saving images to the gallery
      return skipIfExists
          ? await Permission.photos.request().isGranted
          : await Permission.photosAddOnly.request().isGranted;
    }

    return false; // Unsupported platforms
  }

  void showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تم رفض الإذن بشكل دائم', style: context.textTheme.titleLarge),
          content: Text(
            'يجب عليك تفعيل الأذونات من الإعدادات.',
            style: context.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
              child: Text('فتح الإعدادات', style: context.textTheme.titleLarge),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء', style: context.textTheme.titleLarge),
            ),
          ],
        );
      },
    );
  }
}

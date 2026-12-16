import 'dart:async';
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../constants/error_messages_constants.dart';
import '../../networking/type_response.dart';
import '../../services/services_locator.dart';

class FileService {
  final FirebaseStorage _storage = getIt.get<FirebaseStorage>();
  SocketException noInternet = const SocketException(ErrorMessages.noInternetError);
  Duration durationTimeOut = const Duration(minutes: 3);
  Future<Response<String, String>> uploadImage(File imageFile) async {
    try {
      final File compressedFile = await _compressImage(imageFile);
      // Upload the image to Firebase Storage
      TaskSnapshot snapshot = await _storage
          .ref()
          .child('images/${DateTime.now().millisecondsSinceEpoch}')
          .putFile(compressedFile)
          .timeout(durationTimeOut, onTimeout: () => throw noInternet);

      // Get the download URL of the uploaded image
      String downloadUrl = await snapshot.ref
          .getDownloadURL()
          .timeout(durationTimeOut, onTimeout: () => throw noInternet);

      return Success(downloadUrl);
    } catch (error) {
      debugPrint('Error uploading image: $error');
      if (error is SocketException) {
        return Failure(ErrorMessages.noInternetError);
      } else if (error is TimeoutException) {
        return Failure('انتهت مهلة الاتصال بالخادم');
      }
      return Failure('خطأ في رفع الصورة');
    }
  }

  Future<Response<String, String>> uploadImageWithMaxSize(
    File imageFile, {
    int maxBytes = 300 * 1024,
  }) async {
    try {
      final fileType = imageFile.path.split('.').last.toLowerCase();
      final isSupported = [CompressFormat.png.name, CompressFormat.jpeg.name, 'jpg'].contains(fileType);
      if (!isSupported) {
        return Failure('صيغة الصورة غير مدعومة (يسمح فقط JPG/PNG)');
      }

      File workingFile = imageFile;
      if (workingFile.lengthSync() > maxBytes) {
        workingFile = await _compressToMaxSize(workingFile, maxBytes: maxBytes);
      }

      if (workingFile.lengthSync() > maxBytes) {
        return Failure('حجم الصورة يجب ألا يتجاوز 300 كيلوبايت');
      }

      final TaskSnapshot snapshot = await _storage
          .ref()
          .child('images/${DateTime.now().millisecondsSinceEpoch}')
          .putFile(workingFile)
          .timeout(durationTimeOut, onTimeout: () => throw noInternet);

      final String downloadUrl = await snapshot.ref
          .getDownloadURL()
          .timeout(durationTimeOut, onTimeout: () => throw noInternet);

      return Success(downloadUrl);
    } catch (error) {
      debugPrint('Error uploading image: $error');
      if (error is SocketException) {
        return Failure(ErrorMessages.noInternetError);
      } else if (error is TimeoutException) {
        return Failure('انتهت مهلة الاتصال بالخادم');
      }
      return Failure('خطأ في رفع الصورة');
    }
  }

  Future<File> _compressImage(File imageFile) async {
    try {
      String fileType = imageFile.path.split('.').last;
      if ([CompressFormat.png.name, CompressFormat.jpeg.name].contains(fileType)) {
        final String targetPath = '${imageFile.path}_compressed.$fileType';
        final XFile? result = await FlutterImageCompress.compressAndGetFile(
          imageFile.absolute.path, // Source file path
          targetPath, // Target file path
          quality: 70, // Compression quality (0 = lowest, 100 = highest)
          format: CompressFormat.values.byName(fileType),
        );
        if (result == null) return imageFile;

        return File(result.path);
      }
      return imageFile;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return imageFile;
    }
  }

  Future<File> _compressToMaxSize(
    File imageFile, {
    required int maxBytes,
  }) async {
    try {
      String fileType = imageFile.path.split('.').last.toLowerCase();
      if (fileType == 'jpg') fileType = CompressFormat.jpeg.name;
      if (![CompressFormat.png.name, CompressFormat.jpeg.name].contains(fileType)) {
        return imageFile;
      }

      int quality = 85;
      File current = imageFile;
      while (current.lengthSync() > maxBytes && quality >= 30) {
        final String targetPath = '${imageFile.path}_compressed_$quality.$fileType';
        final XFile? result = await FlutterImageCompress.compressAndGetFile(
          current.absolute.path,
          targetPath,
          quality: quality,
          format: CompressFormat.values.byName(fileType),
        );
        if (result == null) break;
        current = File(result.path);
        quality -= 10;
      }
      return current;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return imageFile;
    }
  }

  Future<Response<String, bool>> deleteFile(String url) async {
    try {
      await FirebaseStorage.instance.refFromURL(url).delete();
      debugPrint('Deleted successfully');

      return Success(true);
    } catch (e) {
      String messageError = 'Error deleting db from cloud: $e';
      return Failure(messageError);
    }
  }
}

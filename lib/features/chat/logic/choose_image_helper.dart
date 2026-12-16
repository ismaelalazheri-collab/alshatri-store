import 'dart:io';
import 'dart:ui';

import 'package:building_materials/core/constants/app_icons.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/features/chat/logic/re_view_image_bottom_sheet.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/services/notifications/notification_service.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/utils/image/file_service.dart';
import '../../../core/widgets/custom_toast.dart';
import '../data/chat_repository.dart';

class ChooseImageHelper {
  final BuildContext context;
  final _picker = ImagePicker();

  final String token;
  final String receivedMToken;
  final String receivedUserID;
  final _chatService = NotificationService();

  ChooseImageHelper({
    required this.context,
    required this.token,
    required this.receivedMToken,
    required this.receivedUserID,
  });
  Future showImageOptions() async {
    await showGeneralDialog(
      context: context,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
          child: Dialog(
            surfaceTintColor: Colors.white.withValues(alpha: 0.2),
            insetPadding: EdgeInsets.zero,
            alignment: Alignment.center,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: context.themeData.cardColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              height: 150.h,
              width: context.width * 0.9,
              child: _dialogBodyContent(context),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        Animation<double> customAnima = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.8),
            end: const Offset(0, 0.4),
          ).animate(customAnima),
          child: child,
        );
      },
    );
  }

  Column _dialogBodyContent(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10.h),
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              visualDensity: const VisualDensity(vertical: -4, horizontal: 4),
              onPressed: () => Navigator.pop(context),
              icon: Icon(AppIcons.close, color: AppColors.iconColor, size: defaultIconSize.w - 3),
            ),
            const Spacer(),
            Text('حدد صورة', style: context.textTheme.titleLarge),
            const Spacer(flex: 2),
          ],
        ),
        SizedBox(height: 10.h),
        Flexible(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _imageTypeWidget(
                context: context,
                icon: AppIcons.galleryAdd,
                title: 'اختيار من المعرض',
                onSelect: () {
                  Navigator.pop(context);

                  _getImageFromGallery();
                },
              ),
              _imageTypeWidget(
                context: context,
                icon: AppIcons.cameraAdd,
                title: 'التقاط صورة',
                onSelect: () {
                  Navigator.pop(context);

                  _getImageFromCamera();
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
      ],
    );
  }

  InkWell _imageTypeWidget({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onSelect,
  }) {
    return InkWell(
      onTap: onSelect,
      child: Column(
        children: [
          Flexible(child: Icon(icon)),
          Flexible(child: Text(title, style: context.textTheme.titleMedium)),
        ],
      ),
    );
  }

  Future _getImageFromCamera() async {
    XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      if (!context.mounted) return;

      ReViewImageBottomSheet.show(
        filterContext: context,
        image: File(pickedFile.path),
        onSendMessage: () async => await sendMessage(
          pickedFile: pickedFile,
          receivedUserID: receivedUserID,
          receivedMToken: receivedMToken,
          token: token,
        ),
      );
    }
  }

  Future _getImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (!context.mounted) return;
      ReViewImageBottomSheet.show(
        filterContext: context,
        image: File(pickedFile.path),
        onSendMessage: () async => await sendMessage(
          pickedFile: pickedFile,
          receivedUserID: receivedUserID,
          receivedMToken: receivedMToken,
          token: token,
        ),
      );
    }
  }

  Future<void> sendMessage({
    required XFile pickedFile,
    required String receivedUserID,
    required String receivedMToken,
    required String? token,
  }) async {
    if (token.isEmptyOrNull) {
      CustomToast.showErrorToast('Token is empty');
      return;
    }
    context.showLoading(loadingWidget: const CupertinoActivityIndicator(color: AppColors.white));
    try {
      final responseUploadImage = await FileService().uploadImage(File(pickedFile.path));
      if (responseUploadImage is Success) {
        await _handleSuccessfulUpload(
          responseUploadImage: responseUploadImage,
          receivedMToken: receivedMToken,
          receivedUserID: receivedUserID,
          token: token!,
        );
        if (!context.mounted) return;
      } else {
        final errorMessage = responseUploadImage.failure?.toString() ?? 'Unknown error';
        CustomToast.showErrorToast(errorMessage);
      }
    } catch (e) {
      if (!context.mounted) return;
      CustomToast.showErrorToast('An error occurred: $e');
    } finally {
      if (context.mounted) {
        Navigator.pop(context); // Dismiss the loading dialog
      }
    }
  }

  Future<void> _handleSuccessfulUpload({
    required Response<String, String> responseUploadImage,
    required String receivedUserID,
    required String receivedMToken,
    required String token,
  }) async {
    await getIt.get<ChatRepository>().sendMessage(
      message: responseUploadImage.success.validate(),
      receiverID: receivedUserID,
    );
    await _chatService.sendPushMessage(
      receivedMToken,
      token,
      '📷 صورة',
      getIt<UserHelper>().getUsername(),
      getIt.get<FirebaseAuth>().currentUser!.uid,
      getIt<UserHelper>().getImageUri(),
    );
  }
}

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../widgets/custom_toast.dart';

part 'select_image_state.dart';

class SelectImageCubit extends Cubit<SelectImageState> {
  SelectImageCubit() : super(SelectImageInitial());
  static SelectImageCubit get(BuildContext context) => BlocProvider.of(context);
  late AnimationController addImageAnimationController;
  List<File> selectedImages = [];
  List<String> deletedImages = [];

  bool showIconDelete = false;
  int imageReviewIndex = 0;
  File? file;
  Future<void> pickImagesFromGallery(BuildContext context) async {
    try {
      final pickedImages = await ImagePicker().pickImage(
        imageQuality: 70,
        source: ImageSource.gallery,
      );

      if (pickedImages != null) {
        file = File(pickedImages.path);
      }
      emit(OnPickImage(file: file));
    } catch (e) {
      if (context.mounted) {
        await onThrowErrorPermission(context);
      }
    }
  }

  Future<void> pickMultiImageGallery() async {
    final pickedImages = await ImagePicker().pickMultiImage(imageQuality: 70);
    selectedImagesMethod(pickedImages);
  }

  void selectedImagesMethod(List<XFile> pickedImages) {
    selectedImages.addAll(pickedImages.map((pickedImage) => File(pickedImage.path)).toList());
    if (selectedImages.length > 5) {
      CustomToast.showErrorToast('يجب تحديد ٥ صور كحد اقصى');
      selectedImages = selectedImages.take(5).toList();
    }
    if (pickedImages.isNotEmpty) addImageAnimationController.forward();
    emit(OnPickMultiImage());
  }

  Future<void> pickImagesFromCamera(BuildContext context) async {
    try {
      final pickedImage = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      if (pickedImage != null) {
        file = File(pickedImage.path);
        emit(OnPickImage(file: file));
      }
    } catch (e) {
      if (context.mounted) {
        await onThrowErrorPermission(context);
      }
    }
  }

  Future<void> onThrowErrorPermission(BuildContext context) async {
    var status = await Permission.photos.status;
    if (status.isDenied) {
      debugPrint('تم الرفض');
    } else {
      if (context.mounted) {
        showCupertinoDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('تم رفض الإذن'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => openAppSettings(),
                child: const Text('الاعدادات'),
              ),
            ],
            content: const Text('السماح بالوصول إلى المعرض والصور'),
          ),
        );
      }
    }
  }

  void deleteImage(int index) {
    if (selectedImages.length == 1) {
      addImageAnimationController.reverse().whenComplete(() {
        selectedImages.removeAt(index);

        emit(DeleteImage());
      });
    } else {
      onSelectedReviewImage(selectedImages.length - 2);
      selectedImages.removeAt(index);
      emit(DeleteImage());
    }
  }

  void onSelectedReviewImage(int index) {
    if (index != imageReviewIndex) {
      imageReviewIndex = index;
      emit(OnSelectedReviewImage());

      Future.delayed(const Duration(seconds: 1), () {
        showIconDelete = true;
        emit(OnSelectedReviewImage());
      });
    }
  }

  void clearImage() => file = null;
  void clearSelectedImages() => selectedImages.clear();

  void setState() => emit(OnPickImage(file: file));
}

import 'dart:io';

import 'package:building_materials/core/widgets/custom_toast.dart';
import 'package:building_materials/features/services/data/models/service_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

part 'service_images_state.dart';

class ServiceImagesCubit extends Cubit<ServiceImagesState> {
  ServiceImagesCubit() : super(ServiceImagesState.initial());

  static const int maxImageBytes = 500 * 1024;

  final ImagePicker _picker = ImagePicker();

  bool _slotFilled(int index) {
    if (state.localFiles[index] != null) return true;
    final u = state.remoteUrls[index];
    return u != null && u.isNotEmpty;
  }

  int get filledSlotsCount {
    var c = 0;
    for (var i = 0; i < 3; i++) {
      if (_slotFilled(i)) c++;
    }
    return c;
  }

  bool get hasAtLeastOne => filledSlotsCount >= 1;

  /// إرجاع المسارات/الروابط للخانات المعبّأة فقط (تجاهل الفارغة).
  List<String> resolveImagePathsForSubmit() {
    final List<String> result = [];
    for (var i = 0; i < 3; i++) {
      final local = state.localFiles[i];
      if (local != null) {
        result.add(local.path);
        continue;
      }
      final url = state.remoteUrls[i];
      if (url != null && url.isNotEmpty) result.add(url);
    }
    return result;
  }

  void seedFromService(ServiceModel service) {
    if (service.images.isEmpty) return;
    final remotes = <String?>[null, null, null];
    for (var i = 0; i < service.images.length && i < 3; i++) {
      remotes[i] = service.images[i];
    }
    emit(
      ServiceImagesState(
        localFiles: const [null, null, null],
        remoteUrls: remotes,
      ),
    );
  }

  Future<void> pickForIndexFromGallery(BuildContext context, int index) async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked == null) return;
      await _tryAcceptImage(File(picked.path), index);
    } catch (_) {
      if (context.mounted) await _onThrowErrorPermission(context);
    }
  }

  Future<void> pickForIndexFromCamera(BuildContext context, int index) async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
      if (picked == null) return;
      await _tryAcceptImage(File(picked.path), index);
    } catch (_) {
      if (context.mounted) await _onThrowErrorPermission(context);
    }
  }

  Future<void> _tryAcceptImage(File file, int index) async {
    final bytes = await file.length();
    if (bytes > maxImageBytes) {
      CustomToast.showErrorToast('لا يمكن إضافة صورة بحجم أعلى من 500 كيلوبايت');
      return;
    }
    _setLocalAt(index, file);
  }

  void removeAt(int index) {
    final locals = [...state.localFiles];
    final remotes = [...state.remoteUrls];
    locals[index] = null;
    remotes[index] = null;
    emit(state.copyWith(localFiles: locals, remoteUrls: remotes));
  }

  void reorder(int oldIndex, int newIndex) {
    final locals = [...state.localFiles];
    final remotes = [...state.remoteUrls];
    if (newIndex > oldIndex) newIndex -= 1;
    final l = locals.removeAt(oldIndex);
    final r = remotes.removeAt(oldIndex);
    locals.insert(newIndex, l);
    remotes.insert(newIndex, r);
    emit(state.copyWith(localFiles: locals, remoteUrls: remotes));
  }

  void _setLocalAt(int index, File file) {
    final locals = [...state.localFiles];
    final remotes = [...state.remoteUrls];
    locals[index] = file;
    remotes[index] = null;
    emit(state.copyWith(localFiles: locals, remoteUrls: remotes));
  }

  Future<void> _onThrowErrorPermission(BuildContext context) async {
    final status = await Permission.photos.status;
    if (status.isDenied) {
      CustomToast.showErrorToast('تم رفض الإذن للوصول للصور');
      return;
    }
    await openAppSettings();
  }
}

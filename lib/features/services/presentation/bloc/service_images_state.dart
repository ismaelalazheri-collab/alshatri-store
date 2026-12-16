part of 'service_images_cubit.dart';

class ServiceImagesState {
  final List<File?> localFiles;
  final List<String?> remoteUrls;

  const ServiceImagesState({
    required this.localFiles,
    required this.remoteUrls,
  });

  factory ServiceImagesState.initial() {
    return const ServiceImagesState(
      localFiles: [null, null, null],
      remoteUrls: [null, null, null],
    );
  }

  ServiceImagesState copyWith({
    List<File?>? localFiles,
    List<String?>? remoteUrls,
  }) {
    return ServiceImagesState(
      localFiles: localFiles ?? this.localFiles,
      remoteUrls: remoteUrls ?? this.remoteUrls,
    );
  }
}

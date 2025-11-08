import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/storage_service.dart';
import '../services/camera_service.dart';
import '../services/image_processing_service.dart';

part 'providers.g.dart';

@riverpod
StorageService storageService(StorageServiceRef ref) {
  final service = StorageService();
  ref.onDispose(() => service.close());
  return service;
}

@riverpod
CameraService cameraService(CameraServiceRef ref) {
  return CameraService();
}

@riverpod
ImageProcessingService imageProcessingService(ImageProcessingServiceRef ref) {
  return ImageProcessingService();
}

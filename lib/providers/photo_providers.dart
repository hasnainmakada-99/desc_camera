import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/photo_model.dart';
import '../services/storage_service.dart';
import '../services/camera_service.dart';
import '../services/image_processing_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  final service = StorageService();
  ref.onDispose(() => service.close());
  return service;
});

final cameraServiceProvider = Provider<CameraService>((ref) {
  return CameraService();
});

final imageProcessingServiceProvider = Provider<ImageProcessingService>((ref) {
  return ImageProcessingService();
});

final imagePickerProvider = Provider<ImagePicker>((ref) {
  return ImagePicker();
});

// Camera state providers
final availableCamerasProvider = FutureProvider<List<CameraDescription>>((
  ref,
) async {
  final cameraService = ref.watch(cameraServiceProvider);
  return await cameraService.getAvailableCameras();
});

final cameraPermissionProvider = FutureProvider<bool>((ref) async {
  final cameraService = ref.watch(cameraServiceProvider);
  return await cameraService.requestCameraPermission();
});

// Photos state
class PhotosNotifier extends StateNotifier<List<PhotoModel>> {
  PhotosNotifier(this.storageService) : super([]) {
    _loadPhotos();
  }

  final StorageService storageService;

  void _loadPhotos() {
    final photos = storageService.getAllPhotos();
    photos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = photos;
  }

  Future<void> addPhoto(PhotoModel photo) async {
    await storageService.savePhoto(photo);
    _loadPhotos();
  }

  Future<void> deletePhoto(String id) async {
    await storageService.deletePhoto(id);
    _loadPhotos();
  }

  void refresh() {
    _loadPhotos();
  }
}

final photosProvider = StateNotifierProvider<PhotosNotifier, List<PhotoModel>>((
  ref,
) {
  final storageService = ref.watch(storageServiceProvider);
  return PhotosNotifier(storageService);
});

// Photo capture controller
class PhotoCaptureController {
  PhotoCaptureController(this.ref);

  final Ref ref;

  Future<bool> capturePhoto({
    required String imagePath,
    required String note,
    required bool isFrontCamera,
  }) async {
    try {
      final imageProcessing = ref.read(imageProcessingServiceProvider);
      final storage = ref.read(storageServiceProvider);
      final photosNotifier = ref.read(photosProvider.notifier);

      // Read image bytes
      final imageBytes = await File(imagePath).readAsBytes();

      // Process image with note
      final processedBytes = await imageProcessing.addNoteToImage(
        imageBytes: imageBytes,
        note: note,
      );

      // Generate file name and path
      final timestamp = DateTime.now();
      final fileName = imageProcessing.generateFileName(note, timestamp);
      final filePath = '${storage.photosDirectory.path}/$fileName';

      // Save processed image
      await imageProcessing.saveAnnotatedImage(
        imageBytes: processedBytes,
        filePath: filePath,
      );

      // Delete temporary file
      try {
        await File(imagePath).delete();
      } catch (_) {
        // Ignore deletion errors
      }

      // Create photo model
      final photo = PhotoModel(
        id: const Uuid().v4(),
        filePath: filePath,
        note: note,
        createdAt: timestamp,
        isFrontCamera: isFrontCamera,
      );

      // Save to database
      await photosNotifier.addPhoto(photo);

      // Save to device gallery (main memory)
      await storage.saveToGallery(filePath, fileName);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deletePhoto(String id) async {
    final photosNotifier = ref.read(photosProvider.notifier);
    await photosNotifier.deletePhoto(id);
  }
}

final photoCaptureControllerProvider = Provider<PhotoCaptureController>((ref) {
  return PhotoCaptureController(ref);
});

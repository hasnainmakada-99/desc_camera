import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import '../models/photo_model.dart';

class StorageService {
  static const String _photosBoxName = 'photos';
  static const String _photosDirName = 'annotated_photos';

  Box<PhotoModel>? _photosBox;
  Directory? _photosDirectory;

  Future<void> initialize() async {
    final appDir = await getApplicationDocumentsDirectory();
    Hive.init(appDir.path);

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PhotoModelAdapter());
    }

    _photosBox = await Hive.openBox<PhotoModel>(_photosBoxName);

    _photosDirectory = Directory('${appDir.path}/$_photosDirName');
    if (!await _photosDirectory!.exists()) {
      await _photosDirectory!.create(recursive: true);
    }
  }

  Directory get photosDirectory {
    if (_photosDirectory == null) {
      throw StateError('StorageService not initialized');
    }
    return _photosDirectory!;
  }

  /// Save photo to both app storage and device gallery
  Future<void> savePhoto(PhotoModel photo) async {
    await _photosBox?.put(photo.id, photo);
  }

  /// Save image to device gallery (main memory)
  Future<bool> saveToGallery(String filePath, String fileName) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return false;
      }

      // Gal package handles permissions automatically
      await Gal.putImage(filePath, album: 'Desc Camera');

      return true;
    } catch (e) {
      print('Error saving to gallery: $e');
      return false;
    }
  }

  Future<void> deletePhoto(String id) async {
    final photo = _photosBox?.get(id);
    if (photo != null) {
      final file = File(photo.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _photosBox?.delete(id);
    }
  }

  List<PhotoModel> getAllPhotos() {
    return _photosBox?.values.toList() ?? [];
  }

  Stream<List<PhotoModel>> watchPhotos() {
    return _photosBox!.watch().map((event) => getAllPhotos());
  }

  Future<void> close() async {
    await _photosBox?.close();
  }
}

import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  List<CameraDescription>? _cameras;

  Future<List<CameraDescription>> getAvailableCameras() async {
    _cameras ??= await availableCameras();
    return _cameras!;
  }

  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.camera.request();
    if (result.isGranted) {
      return true;
    }

    if (result.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }

  CameraDescription? getFrontCamera() {
    return _cameras?.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => _cameras!.first,
    );
  }

  CameraDescription? getBackCamera() {
    return _cameras?.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras!.first,
    );
  }

  CameraDescription? getCameraByIndex(int index) {
    if (_cameras == null || index < 0 || index >= _cameras!.length) {
      return null;
    }
    return _cameras![index];
  }
}

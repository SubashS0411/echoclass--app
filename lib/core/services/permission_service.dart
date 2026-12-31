import 'package:permission_handler/permission_handler.dart';

enum CameraAccessStatus { granted, denied, permanentlyDenied }

abstract interface class PermissionService {
  Future<CameraAccessStatus> checkCamera();
  Future<CameraAccessStatus> requestCamera();
  Future<bool> openSettings();
}

class FlutterPermissionService implements PermissionService {
  const FlutterPermissionService();

  @override
  Future<CameraAccessStatus> checkCamera() async {
    final status = await Permission.camera.status;
    return _map(status);
  }

  @override
  Future<CameraAccessStatus> requestCamera() async {
    final status = await Permission.camera.request();
    return _map(status);
  }

  @override
  Future<bool> openSettings() => openAppSettings();

  CameraAccessStatus _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return CameraAccessStatus.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraAccessStatus.permanentlyDenied;
    }
    return CameraAccessStatus.denied;
  }
}

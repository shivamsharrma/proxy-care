import 'package:permission_handler/permission_handler.dart';

import 'camera_permission.dart';

/// [CameraPermission] through the operating system's permission prompt and
/// app settings (Android, iOS).
final class SystemCameraPermission implements CameraPermission {
  /// Creates the permission.
  const SystemCameraPermission();

  @override
  Future<CameraPermissionStatus> request() async {
    final status = await Permission.camera.request();
    return switch (status) {
      PermissionStatus.granted || PermissionStatus.limited || PermissionStatus.provisional => CameraPermissionStatus.granted,
      PermissionStatus.denied => CameraPermissionStatus.denied,
      PermissionStatus.permanentlyDenied || PermissionStatus.restricted => CameraPermissionStatus.permanentlyDenied,
    };
  }

  @override
  bool get canOpenSettings => true;

  @override
  Future<bool> openSettings() => openAppSettings();
}

/// [CameraPermission] where the camera asks for itself (a browser): the
/// browser shows its own prompt when the camera opens, and a refusal comes
/// back from the camera as `PhotoCaptureDenied`. A browser has no app
/// settings page to open.
final class CameraPromptsPermission implements CameraPermission {
  /// Creates the permission.
  const CameraPromptsPermission();

  @override
  Future<CameraPermissionStatus> request() async => CameraPermissionStatus.granted;

  @override
  bool get canOpenSettings => false;

  @override
  Future<bool> openSettings() async => false;
}

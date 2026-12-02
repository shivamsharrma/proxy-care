/// Whether the app may use the camera.
enum CameraPermissionStatus {
  /// Allowed.
  granted,

  /// Refused this time; asking again may show the system prompt.
  denied,

  /// Refused for good; only the system settings can allow it.
  permanentlyDenied,
}

/// Asks for camera permission and opens the app's system settings. Pure
/// Dart interface.
abstract interface class CameraPermission {
  /// Asks for camera access when needed and returns the outcome.
  Future<CameraPermissionStatus> request();

  /// Opens the app's page in the device settings; true when it opened.
  Future<bool> openSettings();
}

/// Grants nothing real until a permission package is approved: it reports
/// granted, so the camera (also a placeholder) decides what happens.
///
/// TODO(OQ-15): replace with a `permission_handler` implementation (plus
/// the iOS `NSCameraUsageDescription` and Android camera permission) once
/// the package is approved (security.md, Dependencies).
final class PendingCameraPermission implements CameraPermission {
  /// Creates the permission.
  const PendingCameraPermission();

  @override
  Future<CameraPermissionStatus> request() async => CameraPermissionStatus.granted;

  @override
  Future<bool> openSettings() async => false;
}

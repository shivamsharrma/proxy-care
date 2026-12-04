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

  /// Whether [openSettings] can open anything (false in a browser).
  bool get canOpenSettings;

  /// Opens the app's page in the device settings; true when it opened.
  Future<bool> openSettings();
}

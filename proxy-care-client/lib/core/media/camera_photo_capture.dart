import 'package:material_ui/material_ui.dart';

import 'camera_capture_screen.dart';
import 'photo_capture.dart';

/// [PhotoCapture] with the live camera: opens [CameraCaptureScreen] full
/// screen on the root navigator. Camera only; there is no gallery or file
/// picker path.
final class CameraPhotoCapture implements PhotoCapture {
  /// Creates the capture over the app's root [navigatorKey].
  const CameraPhotoCapture(this.navigatorKey);

  /// The root navigator the camera screen opens on.
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Future<PhotoCaptureResult> takePhoto() async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return const PhotoCaptureUnavailable();
    final result = await navigator.push(
      MaterialPageRoute<PhotoCaptureResult>(fullscreenDialog: true, builder: (_) => const CameraCaptureScreen()),
    );
    return result ?? const PhotoCaptureCancelled();
  }
}

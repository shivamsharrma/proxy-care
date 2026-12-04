import 'dart:typed_data';

/// A photo just taken with the camera, held in memory only. PII: never log
/// or cache it.
final class CapturedPhoto {
  /// Creates the photo.
  const CapturedPhoto({required this.bytes, required this.mimeType});

  /// The encoded image.
  final Uint8List bytes;

  /// `image/jpeg` or `image/png`.
  final String mimeType;

  /// The size in bytes.
  int get sizeBytes => bytes.length;

  /// Omits the image.
  @override
  String toString() => 'CapturedPhoto($mimeType, $sizeBytes bytes)';
}

/// What came back from the camera.
sealed class PhotoCaptureResult {
  const PhotoCaptureResult();
}

/// The person took a photo.
final class PhotoCaptured extends PhotoCaptureResult {
  /// Creates the result.
  const PhotoCaptured(this.photo);

  /// The photo.
  final CapturedPhoto photo;
}

/// The person closed the camera without taking a photo.
final class PhotoCaptureCancelled extends PhotoCaptureResult {
  /// Creates the result.
  const PhotoCaptureCancelled();
}

/// This device has no camera, or the camera could not be opened.
final class PhotoCaptureUnavailable extends PhotoCaptureResult {
  /// Creates the result.
  const PhotoCaptureUnavailable();
}

/// The camera refused access: the browser's camera prompt was refused, or
/// the operating system blocks the camera.
final class PhotoCaptureDenied extends PhotoCaptureResult {
  /// Creates the result.
  const PhotoCaptureDenied();
}

/// Takes a photo with the device camera. Camera only: never the gallery.
/// Pure Dart interface; the caller asks for camera permission first
/// (`CameraPermission`).
abstract interface class PhotoCapture {
  /// Opens the camera and returns the photo the person took and confirmed,
  /// if any.
  Future<PhotoCaptureResult> takePhoto();
}

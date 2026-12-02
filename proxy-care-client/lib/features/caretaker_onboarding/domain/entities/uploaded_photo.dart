/// A profile photo already uploaded to the caretaker's own storage folder.
/// Kept so a failed booking can be retried without uploading again.
final class UploadedPhoto {
  /// Creates the photo.
  const UploadedPhoto({
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
  });

  /// `<auth user id>/<uuid>.jpg` in the `caretaker-photos` bucket.
  final String storagePath;

  /// The object's file name (`<uuid>.jpg`).
  final String fileName;

  /// `image/jpeg` or `image/png`.
  final String mimeType;

  /// The size in bytes.
  final int sizeBytes;

  /// Omits the path.
  @override
  String toString() => 'UploadedPhoto($mimeType, $sizeBytes bytes)';
}

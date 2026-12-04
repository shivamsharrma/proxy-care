import '../../../../core/media/photo_capture.dart';
import '../../../../shared/models/result.dart';
import '../entities/uploaded_photo.dart';

/// Uploads the caretaker's profile photo to their own storage folder.
abstract interface class CaretakerPhotoUploader {
  /// Uploads [photo] as a new object. Fails with `PhotoUploadFailed`.
  Future<Result<UploadedPhoto>> upload(CapturedPhoto photo);
}

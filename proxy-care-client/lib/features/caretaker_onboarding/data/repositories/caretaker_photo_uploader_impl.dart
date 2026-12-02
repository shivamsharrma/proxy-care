import '../../../../core/media/photo_capture.dart';
import '../../../../core/storage/object_storage.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/uploaded_photo.dart';
import '../../domain/failures/caretaker_onboarding_failures.dart';
import '../../domain/repositories/caretaker_photo_uploader.dart';

/// [CaretakerPhotoUploader] over [ObjectStorage]: each photo becomes a new
/// object `<auth user id>/<uuid>.<ext>` in the `caretaker-photos` bucket
/// (the bucket's policy allows each person their own folder only). A
/// replaced photo's object is not deleted (OQ-9).
final class CaretakerPhotoUploaderImpl implements CaretakerPhotoUploader {
  /// Creates the uploader for the signed-in person [userId]; [newId]
  /// makes a fresh UUID per upload.
  const CaretakerPhotoUploaderImpl(this._storage, {required this.userId, required this.newId});

  final ObjectStorage _storage;

  /// The signed-in person's auth user id; null when signed out.
  final String? userId;

  /// A new random UUID.
  final String Function() newId;

  /// The bucket for caretaker profile photos.
  static const bucket = 'caretaker-photos';

  @override
  Future<Result<UploadedPhoto>> upload(CapturedPhoto photo) async {
    final owner = userId;
    if (owner == null) return const Failure(PhotoUploadFailed());
    final fileName = '${newId()}.${_extensionOf(photo.mimeType)}';
    final path = '$owner/$fileName';
    try {
      await _storage.upload(bucket: bucket, path: path, bytes: photo.bytes, contentType: photo.mimeType);
    } on ObjectStorageException catch (error) {
      return Failure(PhotoUploadFailed(isNetwork: error.isNetwork));
    }
    return Success(
      UploadedPhoto(storagePath: path, fileName: fileName, mimeType: photo.mimeType, sizeBytes: photo.sizeBytes),
    );
  }

  static String _extensionOf(String mimeType) => mimeType == 'image/png' ? 'png' : 'jpg';
}

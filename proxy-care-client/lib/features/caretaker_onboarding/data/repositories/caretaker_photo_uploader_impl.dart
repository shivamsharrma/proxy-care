import 'package:proxy_care_client/core/media/photo_capture.dart';
import 'package:proxy_care_client/core/storage/object_storage.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_photo_uploader.dart';

/// [CaretakerPhotoUploader] over [ObjectStorage]: each photo becomes a new
/// object `<auth user id>/<uuid>.<ext>` in the `caretaker-photos` bucket
/// (the bucket's policy allows each person their own folder only). A
/// replaced photo's object is not deleted (OQ-9).
final class CaretakerPhotoUploaderImpl implements CaretakerPhotoUploader {
  /// Creates the uploader for the signed-in person [userId]; [newId]
  /// makes a fresh UUID per upload.
  const CaretakerPhotoUploaderImpl(this.objectStorage, {required this.userId, required this.newId});

  final ObjectStorage objectStorage;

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
      await objectStorage.upload(bucket: bucket, path: path, bytes: photo.bytes, contentType: photo.mimeType);
    } on ObjectStorageException catch (error) {
      return Failure(PhotoUploadFailed(isNetwork: error.isNetwork));
    }
    return Success(
      UploadedPhoto(storagePath: path, fileName: fileName, mimeType: photo.mimeType, sizeBytes: photo.sizeBytes),
    );
  }

  static String _extensionOf(String mimeType) => mimeType == 'image/png' ? 'png' : 'jpg';
}

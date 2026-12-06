import 'package:json_annotation/json_annotation.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/request/photo_file_request.g.dart';

/// A photo already uploaded to the `caretaker-photos` bucket.
@JsonSerializable(createFactory: false)
final class PhotoFileRequest {
  const PhotoFileRequest({
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
  });

  /// `<auth user id>/<uuid>.jpg`.
  final String storagePath;

  final String fileName;

  /// `image/jpeg` or `image/png`.
  final String mimeType;

  /// At most 10 MB.
  final int sizeBytes;

  Map<String, dynamic> toJson() => _$PhotoFileRequestToJson(this);
}

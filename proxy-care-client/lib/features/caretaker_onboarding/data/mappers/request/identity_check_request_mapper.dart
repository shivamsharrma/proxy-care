import 'package:proxy_care_client/core/formatting/date_time_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/photo_file_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_identity_check_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';

extension UploadedPhotoRequestMapper on UploadedPhoto {
  SaveIdentityCheckRequest toSaveIdentityCheckRequest(DateTime callAt) => SaveIdentityCheckRequest(
    photo: PhotoFileRequest(storagePath: storagePath, fileName: fileName, mimeType: mimeType, sizeBytes: sizeBytes),
    vkycSlotAt: ApiDateTime.formatInstant(callAt),
  );
}

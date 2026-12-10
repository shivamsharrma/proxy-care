import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/photo_file_request.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/request/save_identity_check_request.g.dart';

/// `PUT /caretakers/me/identity-check`.
@JsonSerializable(createFactory: false, explicitToJson: true)
final class SaveIdentityCheckRequest {
  const SaveIdentityCheckRequest({required this.photo, required this.vkycSlotAt});

  final PhotoFileRequest photo;

  /// ISO-8601 with offset.
  final String vkycSlotAt;

  Map<String, dynamic> toJson() => _$SaveIdentityCheckRequestToJson(this);
}

import 'package:json_annotation/json_annotation.dart';

part 'caretaker_request_dtos.g.dart';

/// `SaveBasicInformationRequest` of `PUT /caretakers/me/basic-information`.
@JsonSerializable(createFactory: false, includeIfNull: false)
final class SaveBasicInformationRequestDto {
  /// Creates the request.
  const SaveBasicInformationRequestDto({
    required this.fullName,
    required this.sex,
    required this.age,
    required this.email,
    required this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  /// 2–80 characters, trimmed.
  final String fullName;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String sex;

  /// 18–70.
  final int age;

  /// Lower-cased, at most 254 characters.
  final String email;

  /// 1–300 characters.
  final String residentialAddress;

  /// At most 100 characters; left out when none.
  final String? occupation;

  /// `SINGLE` or `MARRIED`; left out when not given.
  final String? maritalStatus;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SaveBasicInformationRequestDtoToJson(this);
}

/// `SaveIdentityCheckRequest` of `PUT /caretakers/me/identity-check`.
@JsonSerializable(createFactory: false, explicitToJson: true)
final class SaveIdentityCheckRequestDto {
  /// Creates the request.
  const SaveIdentityCheckRequestDto({required this.photo, required this.vkycSlotAt});

  /// The uploaded photo.
  final PhotoFileRequestDto photo;

  /// The call time, ISO-8601 with offset.
  final String vkycSlotAt;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SaveIdentityCheckRequestDtoToJson(this);
}

/// `PhotoFileRequest`: the photo uploaded to the `caretaker-photos` bucket.
@JsonSerializable(createFactory: false)
final class PhotoFileRequestDto {
  /// Creates the entry.
  const PhotoFileRequestDto({
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
  });

  /// `<auth user id>/<uuid>.jpg`.
  final String storagePath;

  /// The object's file name.
  final String fileName;

  /// `image/jpeg` or `image/png`.
  final String mimeType;

  /// At most 10 MB.
  final int sizeBytes;

  /// The JSON object.
  Map<String, dynamic> toJson() => _$PhotoFileRequestDtoToJson(this);
}

/// `VkycBookingRequest` of `PUT /caretakers/me/vkyc-booking`.
@JsonSerializable(createFactory: false)
final class VkycBookingRequestDto {
  /// Creates the request.
  const VkycBookingRequestDto({required this.vkycSlotAt});

  /// The new call time, ISO-8601 with offset.
  final String vkycSlotAt;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$VkycBookingRequestDtoToJson(this);
}

/// `SavePayoutAccountRequest` of `PUT /caretakers/me/payout-account`.
///
/// PII: the holder name and account number; never log it.
@JsonSerializable(createFactory: false)
final class SavePayoutAccountRequestDto {
  /// Creates the request.
  const SavePayoutAccountRequestDto({required this.accountHolderName, required this.accountNumber, required this.ifsc});

  /// 2–80 characters, trimmed.
  final String accountHolderName;

  /// 9–18 digits.
  final String accountNumber;

  /// Upper-case IFSC.
  final String ifsc;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SavePayoutAccountRequestDtoToJson(this);

  /// Omits the PII.
  @override
  String toString() => 'SavePayoutAccountRequestDto($ifsc)';
}

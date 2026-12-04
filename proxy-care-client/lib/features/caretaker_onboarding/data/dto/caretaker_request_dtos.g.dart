// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caretaker_request_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SaveBasicInformationRequestDtoToJson(
  SaveBasicInformationRequestDto instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'sex': instance.sex,
  'age': instance.age,
  'email': instance.email,
  'residentialAddress': instance.residentialAddress,
  'occupation': ?instance.occupation,
  'maritalStatus': ?instance.maritalStatus,
};

Map<String, dynamic> _$SaveIdentityCheckRequestDtoToJson(
  SaveIdentityCheckRequestDto instance,
) => <String, dynamic>{
  'photo': instance.photo.toJson(),
  'vkycSlotAt': instance.vkycSlotAt,
};

Map<String, dynamic> _$PhotoFileRequestDtoToJson(
  PhotoFileRequestDto instance,
) => <String, dynamic>{
  'storagePath': instance.storagePath,
  'fileName': instance.fileName,
  'mimeType': instance.mimeType,
  'sizeBytes': instance.sizeBytes,
};

Map<String, dynamic> _$VkycBookingRequestDtoToJson(
  VkycBookingRequestDto instance,
) => <String, dynamic>{'vkycSlotAt': instance.vkycSlotAt};

Map<String, dynamic> _$SavePayoutAccountRequestDtoToJson(
  SavePayoutAccountRequestDto instance,
) => <String, dynamic>{
  'accountHolderName': instance.accountHolderName,
  'accountNumber': instance.accountNumber,
  'ifsc': instance.ifsc,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/caretaker_onboarding/data/dto/request/save_basic_information_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SaveBasicInformationRequestToJson(
  SaveBasicInformationRequest instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'sex': _$SexEnumMap[instance.sex]!,
  'age': instance.age,
  'email': instance.email,
  'residentialAddress': instance.residentialAddress,
  'occupation': ?instance.occupation,
  'maritalStatus': ?_$MaritalStatusEnumMap[instance.maritalStatus],
};

const _$SexEnumMap = {
  Sex.FEMALE: 'FEMALE',
  Sex.MALE: 'MALE',
  Sex.OTHER: 'OTHER',
};

const _$MaritalStatusEnumMap = {
  MaritalStatus.SINGLE: 'SINGLE',
  MaritalStatus.MARRIED: 'MARRIED',
};

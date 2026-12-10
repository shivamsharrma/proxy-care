// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/caretaker_onboarding/data/dto/response/caretaker_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaretakerResponse _$CaretakerResponseFromJson(Map<String, dynamic> json) => $checkedCreate('CaretakerResponse', json, ($checkedConvert) {
  final val = CaretakerResponse(
    fullName: $checkedConvert('fullName', (v) => v as String?),
    sex: $checkedConvert(
      'sex',
      (v) => $enumDecodeNullable(_$SexEnumMap, v),
    ),
    age: $checkedConvert('age', (v) => (v as num?)?.toInt()),
    email: $checkedConvert('email', (v) => v as String?),
    contactNumber: $checkedConvert('contactNumber', (v) => v as String?),
    residentialAddress: $checkedConvert(
      'residentialAddress',
      (v) => v as String?,
    ),
    occupation: $checkedConvert('occupation', (v) => v as String?),
    maritalStatus: $checkedConvert(
      'maritalStatus',
      (v) => $enumDecodeNullable(_$MaritalStatusEnumMap, v),
    ),
  );
  return val;
});

const _$SexEnumMap = {
  Sex.FEMALE: 'FEMALE',
  Sex.MALE: 'MALE',
  Sex.OTHER: 'OTHER',
};

const _$MaritalStatusEnumMap = {
  MaritalStatus.SINGLE: 'SINGLE',
  MaritalStatus.MARRIED: 'MARRIED',
};

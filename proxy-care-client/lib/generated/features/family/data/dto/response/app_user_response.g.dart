// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/family/data/dto/response/app_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppUserResponse _$AppUserResponseFromJson(Map<String, dynamic> json) => $checkedCreate('AppUserResponse', json, ($checkedConvert) {
  final val = AppUserResponse(
    fullName: $checkedConvert('fullName', (v) => v as String),
    sex: $checkedConvert('sex', (v) => $enumDecode(_$SexEnumMap, v)),
    age: $checkedConvert('age', (v) => (v as num?)?.toInt()),
    address: $checkedConvert('address', (v) => v as String),
    patients: $checkedConvert(
      'patients',
      (v) => (v as List<dynamic>).map((e) => PatientResponse.fromJson(e as Map<String, dynamic>)).toList(),
    ),
  );
  return val;
});

const _$SexEnumMap = {
  Sex.FEMALE: 'FEMALE',
  Sex.MALE: 'MALE',
  Sex.OTHER: 'OTHER',
};

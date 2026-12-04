// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_app_user_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SaveAppUserRequestDtoToJson(
  SaveAppUserRequestDto instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'sex': instance.sex,
  'age': ?instance.age,
  'address': instance.address,
  'patients': instance.patients.map((e) => e.toJson()).toList(),
};

Map<String, dynamic> _$SavePatientRequestDtoToJson(
  SavePatientRequestDto instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'relation': instance.relation,
  'fullName': instance.fullName,
  'age': instance.age,
  'sex': instance.sex,
  'mobile': ?instance.mobile,
  'address': instance.address,
  'mobilityCategory': instance.mobilityCategory,
  'healthNotes': ?instance.healthNotes,
};

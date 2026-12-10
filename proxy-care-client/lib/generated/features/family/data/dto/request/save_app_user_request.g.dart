// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/family/data/dto/request/save_app_user_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SaveAppUserRequestToJson(SaveAppUserRequest instance) => <String, dynamic>{
  'fullName': instance.fullName,
  'sex': _$SexEnumMap[instance.sex]!,
  'age': ?instance.age,
  'address': instance.address,
  'patients': instance.patients.map((e) => e.toJson()).toList(),
};

const _$SexEnumMap = {
  Sex.FEMALE: 'FEMALE',
  Sex.MALE: 'MALE',
  Sex.OTHER: 'OTHER',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/family/data/dto/request/save_patient_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SavePatientRequestToJson(SavePatientRequest instance) => <String, dynamic>{
  'id': ?instance.id,
  'relation': _$RelationEnumMap[instance.relation]!,
  'fullName': instance.fullName,
  'age': instance.age,
  'sex': _$SexEnumMap[instance.sex]!,
  'mobile': ?instance.mobile,
  'address': instance.address,
  'mobilityCategory': _$MobilityCategoryEnumMap[instance.mobilityCategory]!,
  'healthNotes': ?instance.healthNotes,
};

const _$RelationEnumMap = {
  Relation.FATHER: 'FATHER',
  Relation.MOTHER: 'MOTHER',
  Relation.SPOUSE: 'SPOUSE',
  Relation.GRANDPARENT: 'GRANDPARENT',
  Relation.SIBLING: 'SIBLING',
  Relation.OTHER: 'OTHER',
};

const _$SexEnumMap = {
  Sex.FEMALE: 'FEMALE',
  Sex.MALE: 'MALE',
  Sex.OTHER: 'OTHER',
};

const _$MobilityCategoryEnumMap = {
  MobilityCategory.AMBULATORY: 'AMBULATORY',
  MobilityCategory.WHEELCHAIR: 'WHEELCHAIR',
  MobilityCategory.BEDRIDDEN: 'BEDRIDDEN',
};

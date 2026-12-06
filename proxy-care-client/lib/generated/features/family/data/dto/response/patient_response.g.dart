// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/family/data/dto/response/patient_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PatientResponse _$PatientResponseFromJson(Map<String, dynamic> json) => $checkedCreate('PatientResponse', json, ($checkedConvert) {
  final val = PatientResponse(
    id: $checkedConvert('id', (v) => v as String),
    relation: $checkedConvert(
      'relation',
      (v) => $enumDecode(_$RelationEnumMap, v),
    ),
    fullName: $checkedConvert('fullName', (v) => v as String),
    age: $checkedConvert('age', (v) => (v as num).toInt()),
    sex: $checkedConvert('sex', (v) => $enumDecode(_$SexEnumMap, v)),
    mobile: $checkedConvert('mobile', (v) => v as String?),
    address: $checkedConvert('address', (v) => v as String),
    mobilityCategory: $checkedConvert(
      'mobilityCategory',
      (v) => $enumDecode(_$MobilityCategoryEnumMap, v),
    ),
    healthNotes: $checkedConvert('healthNotes', (v) => v as String?),
  );
  return val;
});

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

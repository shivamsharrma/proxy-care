// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppUserDto _$AppUserDtoFromJson(Map<String, dynamic> json) => AppUserDto(
  fullName: json['fullName'] as String,
  sex: json['sex'] as String,
  age: (json['age'] as num?)?.toInt(),
  address: json['address'] as String,
  patients: (json['patients'] as List<dynamic>).map((e) => PatientDto.fromJson(e as Map<String, dynamic>)).toList(),
);

PatientDto _$PatientDtoFromJson(Map<String, dynamic> json) => PatientDto(
  id: json['id'] as String,
  relation: json['relation'] as String,
  fullName: json['fullName'] as String,
  age: (json['age'] as num).toInt(),
  sex: json['sex'] as String,
  mobile: json['mobile'] as String?,
  address: json['address'] as String,
  mobilityCategory: json['mobilityCategory'] as String,
  healthNotes: json['healthNotes'] as String?,
);

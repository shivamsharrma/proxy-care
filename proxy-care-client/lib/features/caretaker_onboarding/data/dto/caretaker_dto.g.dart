// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caretaker_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaretakerDto _$CaretakerDtoFromJson(Map<String, dynamic> json) => CaretakerDto(
  fullName: json['fullName'] as String?,
  sex: json['sex'] as String?,
  age: (json['age'] as num?)?.toInt(),
  email: json['email'] as String?,
  contactNumber: json['contactNumber'] as String?,
  residentialAddress: json['residentialAddress'] as String?,
  occupation: json['occupation'] as String?,
  maritalStatus: json['maritalStatus'] as String?,
);

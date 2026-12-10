import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/family/data/dto/response/patient_response.g.dart';

/// One linked family member. An unknown enum value fails the whole response, because every value is sent back on the next save.
@JsonSerializable(createToJson: false, checked: true)
final class PatientResponse {
  const PatientResponse({
    required this.id,
    required this.relation,
    required this.fullName,
    required this.age,
    required this.sex,
    this.mobile,
    required this.address,
    required this.mobilityCategory,
    this.healthNotes,
  });

  factory PatientResponse.fromJson(Map<String, dynamic> json) => _$PatientResponseFromJson(json);

  final String id;

  final Relation relation;

  final String fullName;

  final int age;

  final Sex sex;

  /// E.164.
  final String? mobile;

  final String address;

  final MobilityCategory mobilityCategory;

  final String? healthNotes;
}

import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/family/data/dto/request/save_patient_request.g.dart';

/// One family member in a [SaveAppUserRequest].
@JsonSerializable(createFactory: false, includeIfNull: false)
final class SavePatientRequest {
  const SavePatientRequest({
    this.id,
    required this.relation,
    required this.fullName,
    required this.age,
    required this.sex,
    this.mobile,
    required this.address,
    required this.mobilityCategory,
    this.healthNotes,
  });

  /// The patient to edit; left out for a new family member.
  final String? id;

  final Relation relation;

  /// 2–80 characters, trimmed.
  final String fullName;

  /// 0–120.
  final int age;

  final Sex sex;

  /// E.164 (`+91` then 10 digits).
  final String? mobile;

  /// 1–300 characters.
  final String address;

  final MobilityCategory mobilityCategory;

  /// At most 500 characters.
  final String? healthNotes;

  Map<String, dynamic> toJson() => _$SavePatientRequestToJson(this);
}

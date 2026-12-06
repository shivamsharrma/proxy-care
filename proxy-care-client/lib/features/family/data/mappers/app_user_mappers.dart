import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/relation.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/data/dto/app_user_dto.dart';
import 'package:proxy_care_client/features/family/data/dto/save_app_user_request_dto.dart';

/// Maps `AppUserResponse`. An unknown enum value is a [FormatException]:
/// every value is sent back on the next save, so none may be lost.
extension AppUserDtoMapper on AppUserDto {
  /// The domain profile.
  UserProfile toEntity() => UserProfile(
    fullName: fullName,
    sex: sexOf(sex),
    age: age,
    address: address,
    patients: [for (final patient in patients) patient.toEntity()],
  );
}

/// Maps `PatientResponse`.
extension PatientDtoMapper on PatientDto {
  /// The domain patient.
  Patient toEntity() => Patient(
    id: id,
    relation: _relationOf(relation),
    fullName: fullName,
    age: age,
    sex: sexOf(sex),
    mobile: _mobileOf(mobile),
    address: address,
    mobilityCategory: _mobilityOf(mobilityCategory),
    healthNotes: healthNotes,
  );
}

/// The `POST`/`PUT /users/me` body for [profile].
SaveAppUserRequestDto saveAppUserRequestOf(UserProfile profile) => SaveAppUserRequestDto(
  fullName: profile.fullName,
  sex: sexWireName(profile.sex),
  age: profile.age,
  address: profile.address,
  patients: [for (final patient in profile.patients) _savePatientRequestOf(patient)],
);

SavePatientRequestDto _savePatientRequestOf(Patient patient) => SavePatientRequestDto(
  id: patient.id,
  relation: _relationWireName(patient.relation),
  fullName: patient.fullName,
  age: patient.age,
  sex: sexWireName(patient.sex),
  mobile: patient.mobile?.e164,
  address: patient.address,
  mobilityCategory: _mobilityWireName(patient.mobilityCategory),
  healthNotes: patient.healthNotes,
);

/// [Sex] for the API's `FEMALE`, `MALE` or `OTHER`.
Sex sexOf(String wire) => switch (wire) {
  'FEMALE' => Sex.female,
  'MALE' => Sex.male,
  'OTHER' => Sex.other,
  _ => throw FormatException('Unknown sex: $wire'),
};

/// The API's name for [sex].
String sexWireName(Sex sex) => switch (sex) {
  Sex.female => 'FEMALE',
  Sex.male => 'MALE',
  Sex.other => 'OTHER',
};

Relation _relationOf(String wire) => switch (wire) {
  'FATHER' => Relation.father,
  'MOTHER' => Relation.mother,
  'SPOUSE' => Relation.spouse,
  'GRANDPARENT' => Relation.grandparent,
  'SIBLING' => Relation.sibling,
  'OTHER' => Relation.other,
  _ => throw FormatException('Unknown relation: $wire'),
};

String _relationWireName(Relation relation) => switch (relation) {
  Relation.father => 'FATHER',
  Relation.mother => 'MOTHER',
  Relation.spouse => 'SPOUSE',
  Relation.grandparent => 'GRANDPARENT',
  Relation.sibling => 'SIBLING',
  Relation.other => 'OTHER',
};

MobilityCategory _mobilityOf(String wire) => switch (wire) {
  'AMBULATORY' => MobilityCategory.ambulatory,
  'WHEELCHAIR' => MobilityCategory.wheelchair,
  'BEDRIDDEN' => MobilityCategory.bedridden,
  _ => throw FormatException('Unknown mobility category: $wire'),
};

String _mobilityWireName(MobilityCategory category) => switch (category) {
  MobilityCategory.ambulatory => 'AMBULATORY',
  MobilityCategory.wheelchair => 'WHEELCHAIR',
  MobilityCategory.bedridden => 'BEDRIDDEN',
};

// The server only stores valid numbers; an unreadable one is dropped
// rather than failing the whole profile.
IndianMobileNumber? _mobileOf(String? e164) => e164 == null ? null : IndianMobileNumber.tryParseInternational(e164);

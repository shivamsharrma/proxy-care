import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';
import 'package:proxy_care_client/features/family/presentation/models/family_member_field_error.dart';
import 'package:proxy_care_client/features/family/presentation/models/user_profile_field_error.dart';

/// The words the family forms show under a field.
extension FamilyFieldErrorMessages on AppLocalizations {
  /// The words for what an Add family member field shows.
  String familyMemberFieldErrorMessage(FamilyMemberFieldError error) => switch (error) {
    FamilyMemberFieldError.fullNameMissing => familyMemberNameMissing,
    FamilyMemberFieldError.fullNameTooShort => familyNameTooShort(PatientRules.nameMinLength),
    FamilyMemberFieldError.fullNameTooLong => familyNameTooLong(PatientRules.nameMaxLength),
    FamilyMemberFieldError.fullNameInvalidCharacters => familyNameInvalid,
    FamilyMemberFieldError.ageMissing => familyMemberAgeMissing,
    FamilyMemberFieldError.ageOutOfRange => familyAgeOutOfRange(PatientRules.age.min, PatientRules.age.max),
    FamilyMemberFieldError.relationMissing => familyMemberRelationMissing,
    FamilyMemberFieldError.sexMissing => familyMemberSexMissing,
    FamilyMemberFieldError.mobileInvalid => familyMemberMobileInvalid,
    FamilyMemberFieldError.addressMissing => familyMemberAddressMissing,
    FamilyMemberFieldError.mobilityMissing => familyMemberMobilityMissing,
  };

  /// The words for what a User profile field shows.
  String userProfileFieldErrorMessage(UserProfileFieldError error) => switch (error) {
    UserProfileFieldError.fullNameMissing => userProfileNameMissing,
    UserProfileFieldError.fullNameTooShort => familyNameTooShort(UserProfileRules.nameMinLength),
    UserProfileFieldError.fullNameTooLong => familyNameTooLong(UserProfileRules.nameMaxLength),
    UserProfileFieldError.fullNameInvalidCharacters => familyNameInvalid,
    UserProfileFieldError.ageOutOfRange => familyAgeOutOfRange(UserProfileRules.age.min, UserProfileRules.age.max),
    UserProfileFieldError.addressMissing => userProfileAddressMissing,
  };
}

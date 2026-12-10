import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';

/// The Add family member (05) form's rules, mirroring the backend's
/// `SavePatientRequest`. Pure Dart.
abstract final class PatientRules {
  /// The shortest accepted name, after trimming.
  static const nameMinLength = 2;

  /// The longest accepted name, after trimming.
  static const nameMaxLength = 80;

  /// The longest accepted address.
  static const addressMaxLength = 300;

  /// The longest accepted health notes.
  static const healthNotesMaxLength = 500;

  /// The required age: 0 to 120.
  static const age = AgeRule(min: 0, max: 120, isRequired: true);

  /// Why [name] is not acceptable, or null.
  static PersonNameProblem? nameProblem(String name) => PersonName.problemOf(name, minLength: nameMinLength, maxLength: nameMaxLength);

  /// Whether [address] is empty or only spaces.
  static bool isAddressMissing(String address) => address.trim().isEmpty;

  /// Whether the optional mobile [digits] were entered but are not a valid
  /// 10-digit mobile number.
  static bool isMobileInvalid(String digits) => digits.isNotEmpty && IndianMobileNumber.tryParse(digits) == null;

  /// [notes] trimmed, or null when there are none.
  static String? healthNotesOf(String notes) {
    final trimmed = notes.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

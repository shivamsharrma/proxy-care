import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';

/// The User profile (04) form's rules, mirroring the backend's
/// `SaveAppUserRequest`. Pure Dart.
abstract final class UserProfileRules {
  /// The shortest accepted name, after trimming.
  static const nameMinLength = 2;

  /// The longest accepted name, after trimming.
  static const nameMaxLength = 50;

  /// The longest accepted address.
  static const addressMaxLength = 300;

  /// The optional age: 18 to 120.
  static const age = AgeRule(min: 18, max: 120, isRequired: false);

  /// Why [name] is not acceptable, or null.
  static PersonNameProblem? nameProblem(String name) => PersonName.problemOf(name, minLength: nameMinLength, maxLength: nameMaxLength);

  /// Whether [address] is empty or only spaces.
  static bool isAddressMissing(String address) => address.trim().isEmpty;
}

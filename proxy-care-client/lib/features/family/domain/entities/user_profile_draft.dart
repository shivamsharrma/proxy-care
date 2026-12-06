import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';

/// The User profile form as typed, before it is validated into a
/// [UserProfile].
///
/// PII: holds the name, age and address; never log it.
final class UserProfileDraft {
  const UserProfileDraft({this.fullName = '', this.sex, this.age = '', this.address = ''});

  final String fullName;
  final Sex? sex;

  /// The age digits as typed; optional.
  final String age;
  final String address;

  PersonNameProblem? get fullNameProblem => UserProfileRules.nameProblem(fullName);

  AgeProblem? get ageProblem => UserProfileRules.age.problemOf(age);

  bool get isAddressMissing => UserProfileRules.isAddressMissing(address);

  /// The normalized profile, or null while a required field is left.
  UserProfile? toUserProfile() {
    final selectedSex = sex;
    if (fullNameProblem != null || selectedSex == null || ageProblem != null || isAddressMissing) return null;
    return UserProfile(
      fullName: PersonName.normalize(fullName),
      sex: selectedSex,
      age: UserProfileRules.age.parse(age),
      address: address.trim(),
    );
  }

  UserProfileDraft copyWith({String? fullName, Sex? sex, String? age, String? address}) => UserProfileDraft(
    fullName: fullName ?? this.fullName,
    sex: sex ?? this.sex,
    age: age ?? this.age,
    address: address ?? this.address,
  );

  @override
  String toString() => 'UserProfileDraft()';
}

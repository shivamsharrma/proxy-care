import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';

/// The C2 Basic information form as typed, before it is validated and
/// normalized into [BasicInformation].
///
/// PII: holds the name, age, email and address; never log it.
final class BasicInformationDraft {
  const BasicInformationDraft({
    this.fullName = '',
    this.sex,
    this.age = '',
    this.email = '',
    this.address = '',
    this.occupation = '',
    this.maritalStatus,
  });

  final String fullName;
  final Sex? sex;

  /// The age digits as typed.
  final String age;
  final String email;
  final String address;
  final String occupation;
  final MaritalStatus? maritalStatus;

  PersonNameProblem? get fullNameProblem => BasicInformationRules.nameProblem(fullName);

  CaretakerAgeProblem? get ageProblem => BasicInformationRules.ageProblem(age);

  EmailProblem? get emailProblem => BasicInformationRules.emailProblem(email);

  bool get isAddressMissing => BasicInformationRules.isAddressMissing(address);

  /// How many required fields are still empty or invalid. [isEmailRejected]
  /// counts the email as invalid, because the server said another
  /// caretaker uses it.
  int requiredFieldsLeft({bool isEmailRejected = false}) => [
    fullNameProblem != null,
    sex == null,
    ageProblem != null,
    emailProblem != null || isEmailRejected,
    isAddressMissing,
  ].where((isLeft) => isLeft).length;

  /// The normalized details, or null while a required field is left.
  BasicInformation? toBasicInformation() {
    final selectedSex = sex;
    if (requiredFieldsLeft() > 0 || selectedSex == null) return null;
    return BasicInformation(
      fullName: PersonName.normalize(fullName),
      sex: selectedSex,
      age: int.parse(age),
      email: BasicInformationRules.normalizeEmail(email),
      residentialAddress: address.trim(),
      occupation: BasicInformationRules.occupationOf(occupation),
      maritalStatus: maritalStatus,
    );
  }

  BasicInformationDraft copyWith({
    String? fullName,
    Sex? sex,
    String? age,
    String? email,
    String? address,
    String? occupation,
    MaritalStatus? maritalStatus,
    bool clearMaritalStatus = false,
  }) => BasicInformationDraft(
    fullName: fullName ?? this.fullName,
    sex: sex ?? this.sex,
    age: age ?? this.age,
    email: email ?? this.email,
    address: address ?? this.address,
    occupation: occupation ?? this.occupation,
    maritalStatus: clearMaritalStatus ? null : maritalStatus ?? this.maritalStatus,
  );

  @override
  String toString() => 'BasicInformationDraft()';
}

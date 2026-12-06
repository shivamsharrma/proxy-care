import 'package:proxy_care_client/shared/models/person_name.dart';

/// Why the caretaker's age is not accepted.
enum CaretakerAgeProblem {
  /// Empty.
  missing,

  /// Under 18.
  underage,

  /// Over the upper limit.
  outOfRange,
}

/// Why the email is not accepted.
enum EmailProblem {
  /// Empty.
  missing,

  /// Not an email address with a dotted domain.
  invalid,
}

/// The C2 Basic information form's rules, mirroring the backend's
/// `SaveBasicInformationRequest`. Pure Dart.
abstract final class BasicInformationRules {
  /// The shortest accepted name, after trimming.
  static const nameMinLength = 2;

  /// The longest accepted name, after trimming.
  static const nameMaxLength = 80;

  /// The youngest accepted age.
  static const minAge = 18;

  /// The oldest accepted age (a placeholder in the spec).
  static const maxAge = 70;

  /// The most digits an age can have.
  static const ageMaxDigits = 3;

  /// The longest accepted email.
  static const emailMaxLength = 254;

  /// The longest accepted residential address.
  static const addressMaxLength = 300;

  /// The longest accepted occupation.
  static const occupationMaxLength = 100;

  /// The backend's pattern, applied to the trimmed, lower-cased email: a
  /// dotted domain is required, so `anita@example` fails.
  static final RegExp _email = RegExp(r'^[a-z0-9._%+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$');

  /// Why [name] is not acceptable, or null.
  static PersonNameProblem? nameProblem(String name) => PersonName.problemOf(name, minLength: nameMinLength, maxLength: nameMaxLength);

  /// Why the [age] digits are not acceptable, or null.
  static CaretakerAgeProblem? ageProblem(String age) {
    if (age.isEmpty) return CaretakerAgeProblem.missing;
    final years = int.tryParse(age);
    if (years == null) return CaretakerAgeProblem.outOfRange;
    if (years < minAge) return CaretakerAgeProblem.underage;
    if (years > maxAge) return CaretakerAgeProblem.outOfRange;
    return null;
  }

  /// Why [email] is not acceptable, or null.
  static EmailProblem? emailProblem(String email) {
    final normalized = normalizeEmail(email);
    if (normalized.isEmpty) return EmailProblem.missing;
    if (normalized.length > emailMaxLength || !_email.hasMatch(normalized)) return EmailProblem.invalid;
    return null;
  }

  /// [email] as it is saved: trimmed and lower-cased.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Whether [address] is empty or only spaces.
  static bool isAddressMissing(String address) => address.trim().isEmpty;

  /// [occupation] trimmed, or null when there is none.
  static String? occupationOf(String occupation) {
    final trimmed = occupation.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

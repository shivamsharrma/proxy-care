import 'package:proxy_care_client/shared/models/person_name.dart';

/// Why an IFSC is not accepted (before looking it up).
enum IfscProblem {
  /// Empty.
  missing,

  /// Not 4 letters, a 0 and 6 letters or digits.
  invalid,
}

/// Why an account number is not accepted.
enum AccountNumberProblem {
  /// Empty.
  missing,

  /// Not 9 to 18 digits.
  invalid,
}

/// Why the re-entered account number is not accepted.
enum ConfirmAccountNumberProblem {
  /// Empty.
  missing,

  /// Different from the account number.
  mismatch,
}

/// The C5 Payout account form's rules, mirroring the backend's
/// `SavePayoutAccountRequest`. Pure Dart.
abstract final class PayoutAccountRules {
  /// The shortest accepted holder name, after trimming.
  static const nameMinLength = 2;

  /// The longest accepted holder name, after trimming.
  static const nameMaxLength = 80;

  /// The fewest digits in an account number.
  static const accountNumberMinLength = 9;

  /// The most digits in an account number.
  static const accountNumberMaxLength = 18;

  /// The length of an IFSC.
  static const ifscLength = 11;

  static final RegExp _ifsc = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
  static final RegExp _accountNumber = RegExp(r'^[0-9]{9,18}$');

  /// Why the holder [name] is not acceptable, or null.
  static PersonNameProblem? holderNameProblem(String name) => PersonName.problemOf(name, minLength: nameMinLength, maxLength: nameMaxLength);

  /// Why [ifsc] (already upper case) is not acceptable, or null.
  static IfscProblem? ifscProblem(String ifsc) {
    if (ifsc.isEmpty) return IfscProblem.missing;
    return _ifsc.hasMatch(ifsc) ? null : IfscProblem.invalid;
  }

  /// Why [number] is not acceptable, or null.
  static AccountNumberProblem? accountNumberProblem(String number) {
    if (number.isEmpty) return AccountNumberProblem.missing;
    return _accountNumber.hasMatch(number) ? null : AccountNumberProblem.invalid;
  }

  /// Why the re-entered [confirmation] of [number] is not acceptable, or
  /// null.
  static ConfirmAccountNumberProblem? confirmationProblem(String number, String confirmation) {
    if (confirmation.isEmpty) return ConfirmAccountNumberProblem.missing;
    return confirmation == number ? null : ConfirmAccountNumberProblem.mismatch;
  }
}

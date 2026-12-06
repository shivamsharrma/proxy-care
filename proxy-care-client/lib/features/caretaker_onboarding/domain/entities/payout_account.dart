import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';

/// The bank details the caretaker submits on C5. Only sent; never stored
/// or cached on the device.
///
/// PII: the holder name and account number; never log them.
final class PayoutDetails {
  const PayoutDetails({required this.accountHolderName, required this.accountNumber, required this.ifsc});

  /// The account holder's name, trimmed.
  final String accountHolderName;

  /// 9–18 digits.
  final String accountNumber;

  /// The IFSC, upper case.
  final String ifsc;

  /// Omits the PII.
  @override
  String toString() => 'PayoutDetails($ifsc)';
}

/// The latest submitted payout account (`PayoutAccountResponse`). Only the
/// last four digits of the account number ever reach the app.
///
/// PII: the holder name; never log it.
final class PayoutAccount {
  const PayoutAccount({
    required this.status,
    this.failure,
    required this.accountHolderName,
    required this.accountLast4,
    required this.ifsc,
    required this.bankName,
    required this.branch,
  });

  /// Where the ₹1 test deposit stands.
  final BankCheckStatus status;

  /// Why the check failed, when it did.
  final BankCheckFailure? failure;

  /// The account holder name submitted.
  final String accountHolderName;

  /// The account number's last four digits.
  final String accountLast4;

  final String ifsc;

  /// The bank's name.
  final String bankName;

  /// The branch name.
  final String branch;

  /// Omits the PII.
  @override
  String toString() => 'PayoutAccount($status)';
}

import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';

/// The C5 Payout account form as typed, before it is validated into
/// [PayoutDetails]. Submitting needs the bank [branch] found for the IFSC.
///
/// PII: holds the holder name and account numbers; never log it.
final class PayoutAccountDraft {
  const PayoutAccountDraft({
    this.holderName = '',
    this.accountNumber = '',
    this.confirmNumber = '',
    this.ifsc = '',
    this.branch,
  });

  final String holderName;
  final String accountNumber;
  final String confirmNumber;

  /// Upper case.
  final String ifsc;

  /// The bank and branch of [ifsc], once found.
  final BankBranch? branch;

  PersonNameProblem? get holderNameProblem => PayoutAccountRules.holderNameProblem(holderName);

  AccountNumberProblem? get accountNumberProblem => PayoutAccountRules.accountNumberProblem(accountNumber);

  ConfirmAccountNumberProblem? get confirmNumberProblem => PayoutAccountRules.confirmationProblem(accountNumber, confirmNumber);

  IfscProblem? get ifscProblem => PayoutAccountRules.ifscProblem(ifsc);

  /// The details to submit, or null while a field is invalid or the bank
  /// branch is not found.
  PayoutDetails? toPayoutDetails() {
    if (holderNameProblem != null || accountNumberProblem != null || confirmNumberProblem != null || branch == null) return null;
    return PayoutDetails(accountHolderName: PersonName.normalize(holderName), accountNumber: accountNumber, ifsc: ifsc);
  }

  PayoutAccountDraft copyWith({
    String? holderName,
    String? accountNumber,
    String? confirmNumber,
    String? ifsc,
    BankBranch? branch,
    bool clearBranch = false,
  }) => PayoutAccountDraft(
    holderName: holderName ?? this.holderName,
    accountNumber: accountNumber ?? this.accountNumber,
    confirmNumber: confirmNumber ?? this.confirmNumber,
    ifsc: ifsc ?? this.ifsc,
    branch: clearBranch ? null : branch ?? this.branch,
  );

  @override
  String toString() => 'PayoutAccountDraft($ifsc)';
}

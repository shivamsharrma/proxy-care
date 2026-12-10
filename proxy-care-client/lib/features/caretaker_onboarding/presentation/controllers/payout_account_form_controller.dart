import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/providers/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/models/payout_account_field_error.dart';

/// The Payout account text fields, for "show the error once the person
/// has left or cleared the field".
enum PayoutField { holderName, accountNumber, confirmNumber, ifsc }

/// Where the IFSC lookup stands.
enum IfscLookup {
  /// Nothing looked up (no well-formed IFSC yet).
  idle,

  loading,

  /// The bank and branch are filled.
  found,

  /// No branch has this IFSC.
  notFound,

  /// The lookup failed for another reason.
  failed,
}

/// What the Payout account screen (C5) shows: the typed values, the IFSC
/// lookup, which fields show their errors, and the submit in progress or
/// its failure.
///
/// PII: holds the holder name and the account numbers. They live only in
/// this state, which is dropped when the screen closes; never log or
/// cache them.
final class PayoutAccountFormState {
  const PayoutAccountFormState({
    this.holderName = '',
    this.accountNumber = '',
    this.confirmNumber = '',
    this.ifsc = '',
    this.bankBranch,
    this.ifscLookup = IfscLookup.idle,
    this.visited = const {},
    this.isSubmitting = false,
    this.submitFailure,
  });

  final String holderName;
  final String accountNumber;
  final String confirmNumber;

  /// Upper case.
  final String ifsc;

  /// The bank and branch of [ifsc], once found.
  final BankBranch? bankBranch;

  final IfscLookup ifscLookup;

  /// The fields the person has left or cleared: only these show errors.
  final Set<PayoutField> visited;

  final bool isSubmitting;

  /// Why the last submit failed, or null.
  final AppFailure? submitFailure;

  PersonNameProblem? get _holderNameProblem => PayoutAccountRules.holderNameProblem(holderName);

  AccountNumberProblem? get _accountNumberProblem => PayoutAccountRules.accountNumberProblem(accountNumber);

  ConfirmAccountNumberProblem? get _confirmNumberProblem => PayoutAccountRules.confirmationProblem(accountNumber, confirmNumber);

  IfscProblem? get _ifscProblem => PayoutAccountRules.ifscProblem(ifsc);

  PayoutAccountFieldError? get holderNameError => switch (_shows(PayoutField.holderName) ? _holderNameProblem : null) {
    null => null,
    PersonNameProblem.missing => PayoutAccountFieldError.holderNameMissing,
    PersonNameProblem.tooShort => PayoutAccountFieldError.holderNameTooShort,
    PersonNameProblem.tooLong => PayoutAccountFieldError.holderNameTooLong,
    PersonNameProblem.invalidCharacters => PayoutAccountFieldError.holderNameInvalidCharacters,
  };

  PayoutAccountFieldError? get accountNumberError => switch (_shows(PayoutField.accountNumber) ? _accountNumberProblem : null) {
    null => null,
    AccountNumberProblem.missing => PayoutAccountFieldError.accountNumberMissing,
    AccountNumberProblem.invalid => PayoutAccountFieldError.accountNumberInvalid,
  };

  PayoutAccountFieldError? get confirmNumberError => switch (_shows(PayoutField.confirmNumber) ? _confirmNumberProblem : null) {
    null => null,
    ConfirmAccountNumberProblem.missing => PayoutAccountFieldError.confirmNumberMissing,
    ConfirmAccountNumberProblem.mismatch => PayoutAccountFieldError.confirmNumberMismatch,
  };

  /// A well-formed IFSC that was looked up shows the lookup's outcome.
  PayoutAccountFieldError? get ifscError => switch (_shows(PayoutField.ifsc) ? _ifscProblem : null) {
    IfscProblem.missing => PayoutAccountFieldError.ifscMissing,
    IfscProblem.invalid => PayoutAccountFieldError.ifscInvalid,
    null => switch (ifscLookup) {
      IfscLookup.notFound => PayoutAccountFieldError.ifscNotFound,
      IfscLookup.failed => PayoutAccountFieldError.ifscLookupFailed,
      IfscLookup.idle || IfscLookup.loading || IfscLookup.found => null,
    },
  };

  /// The details to submit, or null while a field is invalid or the bank
  /// branch is not found.
  PayoutDetails? toPayoutDetails() {
    if (_holderNameProblem != null || _accountNumberProblem != null || _confirmNumberProblem != null || bankBranch == null) return null;
    return PayoutDetails(accountHolderName: PersonName.normalize(holderName), accountNumber: accountNumber, ifsc: ifsc);
  }

  bool get canSubmit => toPayoutDetails() != null && !isSubmitting;

  bool _shows(PayoutField payoutField) => visited.contains(payoutField);

  /// A copy with the given values changed; [submitFailure] is cleared unless passed.
  PayoutAccountFormState copyWith({
    String? holderName,
    String? accountNumber,
    String? confirmNumber,
    String? ifsc,
    BankBranch? bankBranch,
    bool clearBankBranch = false,
    IfscLookup? ifscLookup,
    Set<PayoutField>? visited,
    bool? isSubmitting,
    AppFailure? submitFailure,
  }) => PayoutAccountFormState(
    holderName: holderName ?? this.holderName,
    accountNumber: accountNumber ?? this.accountNumber,
    confirmNumber: confirmNumber ?? this.confirmNumber,
    ifsc: ifsc ?? this.ifsc,
    bankBranch: clearBankBranch ? null : bankBranch ?? this.bankBranch,
    ifscLookup: ifscLookup ?? this.ifscLookup,
    visited: visited ?? this.visited,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    submitFailure: submitFailure,
  );
}

/// The Payout account screen's state. After a failed bank check the saved
/// holder name and IFSC pre-fill it; the account numbers never do.
final payoutAccountFormProvider = AsyncNotifierProvider.autoDispose<PayoutAccountFormController, PayoutAccountFormState>(
  PayoutAccountFormController.new,
  retry: noAutomaticRetry,
);

/// Tracks the edits, looks the IFSC up and submits once per tap.
final class PayoutAccountFormController extends AsyncNotifier<PayoutAccountFormState> {
  @override
  Future<PayoutAccountFormState> build() async {
    final payoutAccount = (await ref.read(payoutRepositoryProvider).fetchPayoutAccount()).getOrThrow();
    if (payoutAccount == null || payoutAccount.status != BankCheckStatus.FAILED) return const PayoutAccountFormState();
    return PayoutAccountFormState(
      holderName: payoutAccount.accountHolderName,
      ifsc: payoutAccount.ifsc,
      bankBranch: BankBranch(ifsc: payoutAccount.ifsc, bankName: payoutAccount.bankName, branch: payoutAccount.branch),
      ifscLookup: IfscLookup.found,
    );
  }

  void editHolderName(String holderName) => _edit(PayoutField.holderName, holderName, (payoutAccountFormState) => payoutAccountFormState.copyWith(holderName: holderName));

  void editAccountNumber(String accountNumber) => _edit(PayoutField.accountNumber, accountNumber, (payoutAccountFormState) => payoutAccountFormState.copyWith(accountNumber: accountNumber));

  void editConfirmNumber(String confirmNumber) => _edit(PayoutField.confirmNumber, confirmNumber, (payoutAccountFormState) => payoutAccountFormState.copyWith(confirmNumber: confirmNumber));

  /// The IFSC (already upper case) changed: the bank details are cleared
  /// and a well-formed IFSC is looked up.
  Future<void> editIfsc(String ifsc) async {
    final payoutAccountFormState = state.value;
    if (payoutAccountFormState == null || ifsc == payoutAccountFormState.ifsc) return;
    final isWellFormed = PayoutAccountRules.ifscProblem(ifsc) == null;
    _edit(
      PayoutField.ifsc,
      ifsc,
      (payoutAccountFormState) => payoutAccountFormState.copyWith(
        ifsc: ifsc,
        clearBankBranch: true,
        ifscLookup: isWellFormed ? IfscLookup.loading : IfscLookup.idle,
      ),
    );
    if (!isWellFormed) return;
    final branchLookupResult = await ref.read(payoutRepositoryProvider).fetchBranch(ifsc);
    if (!ref.mounted || state.value?.ifsc != ifsc) return;
    _update(
      (payoutAccountFormState) => switch (branchLookupResult) {
        Success(value: final bankBranch) => payoutAccountFormState.copyWith(
          bankBranch: bankBranch,
          ifscLookup: IfscLookup.found,
          submitFailure: payoutAccountFormState.submitFailure,
        ),
        Failure(failure: IfscNotFound()) => payoutAccountFormState.copyWith(ifscLookup: IfscLookup.notFound, submitFailure: payoutAccountFormState.submitFailure),
        Failure() => payoutAccountFormState.copyWith(ifscLookup: IfscLookup.failed, submitFailure: payoutAccountFormState.submitFailure),
      },
    );
  }

  /// Focus left [payoutField]: its error shows from now on.
  void leave(PayoutField payoutField) =>
      _update((payoutAccountFormState) => payoutAccountFormState.copyWith(visited: {...payoutAccountFormState.visited, payoutField}, submitFailure: payoutAccountFormState.submitFailure));

  /// Submits the details. True when the application is with the reviewers
  /// and the screen should open Under review. After a submit the state
  /// stays "submitting" so a late second tap cannot send again.
  Future<bool> submit() async {
    final payoutAccountFormState = state.value;
    if (payoutAccountFormState == null || !payoutAccountFormState.canSubmit) return false;
    final payoutDetails = payoutAccountFormState.toPayoutDetails();
    if (payoutDetails == null) return false;
    state = AsyncData(payoutAccountFormState.copyWith(isSubmitting: true));
    final submitResult = await ref.read(submitPayoutAccountProvider).call(payoutDetails);
    if (!ref.mounted) return false;
    switch (submitResult) {
      case Failure(failure: IfscNotFound()):
        state = AsyncData(payoutAccountFormState.copyWith(clearBankBranch: true, ifscLookup: IfscLookup.notFound));
        return false;
      case Failure(:final failure):
        state = AsyncData(payoutAccountFormState.copyWith(submitFailure: failure));
        return false;
      case Success():
        ref.read(kycProgressProvider.notifier).forget();
        return true;
    }
  }

  // A cleared field counts as visited, so "Enter …" shows at once.
  void _edit(PayoutField payoutField, String enteredText, PayoutAccountFormState Function(PayoutAccountFormState) applyChange) => _update((payoutAccountFormState) {
    final changedFormState = applyChange(payoutAccountFormState);
    return enteredText.isEmpty ? changedFormState.copyWith(visited: {...changedFormState.visited, payoutField}) : changedFormState;
  });

  void _update(PayoutAccountFormState Function(PayoutAccountFormState) applyChange) {
    final payoutAccountFormState = state.value;
    if (payoutAccountFormState != null) state = AsyncData(applyChange(payoutAccountFormState));
  }
}

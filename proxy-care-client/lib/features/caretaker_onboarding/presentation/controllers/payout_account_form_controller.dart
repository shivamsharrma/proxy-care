import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account_draft.dart';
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

/// What the Payout account screen (C5) shows: the typed [draft], the IFSC
/// lookup, which fields show their errors, and the submit in progress or
/// its failure.
///
/// PII: holds the holder name and the account numbers. They live only in
/// this state, which is dropped when the screen closes; never log or
/// cache them.
final class PayoutAccountFormState {
  const PayoutAccountFormState({
    this.draft = const PayoutAccountDraft(),
    this.ifscLookup = IfscLookup.idle,
    this.visited = const {},
    this.isSubmitting = false,
    this.submitFailure,
  });

  final PayoutAccountDraft draft;

  final IfscLookup ifscLookup;

  /// The fields the person has left or cleared: only these show errors.
  final Set<PayoutField> visited;

  final bool isSubmitting;

  /// Why the last submit failed, or null.
  final AppFailure? submitFailure;

  BankBranch? get bankBranch => draft.branch;

  PayoutAccountFieldError? get holderNameError => switch (_shows(PayoutField.holderName) ? draft.holderNameProblem : null) {
    null => null,
    PersonNameProblem.missing => PayoutAccountFieldError.holderNameMissing,
    PersonNameProblem.tooShort => PayoutAccountFieldError.holderNameTooShort,
    PersonNameProblem.tooLong => PayoutAccountFieldError.holderNameTooLong,
    PersonNameProblem.invalidCharacters => PayoutAccountFieldError.holderNameInvalidCharacters,
  };

  PayoutAccountFieldError? get accountNumberError => switch (_shows(PayoutField.accountNumber) ? draft.accountNumberProblem : null) {
    null => null,
    AccountNumberProblem.missing => PayoutAccountFieldError.accountNumberMissing,
    AccountNumberProblem.invalid => PayoutAccountFieldError.accountNumberInvalid,
  };

  PayoutAccountFieldError? get confirmNumberError => switch (_shows(PayoutField.confirmNumber) ? draft.confirmNumberProblem : null) {
    null => null,
    ConfirmAccountNumberProblem.missing => PayoutAccountFieldError.confirmNumberMissing,
    ConfirmAccountNumberProblem.mismatch => PayoutAccountFieldError.confirmNumberMismatch,
  };

  /// A well-formed IFSC that was looked up shows the lookup's outcome.
  PayoutAccountFieldError? get ifscError => switch (_shows(PayoutField.ifsc) ? draft.ifscProblem : null) {
    IfscProblem.missing => PayoutAccountFieldError.ifscMissing,
    IfscProblem.invalid => PayoutAccountFieldError.ifscInvalid,
    null => switch (ifscLookup) {
      IfscLookup.notFound => PayoutAccountFieldError.ifscNotFound,
      IfscLookup.failed => PayoutAccountFieldError.ifscLookupFailed,
      IfscLookup.idle || IfscLookup.loading || IfscLookup.found => null,
    },
  };

  bool get canSubmit => draft.toPayoutDetails() != null && !isSubmitting;

  bool _shows(PayoutField field) => visited.contains(field);

  /// A copy with the given values changed; [submitFailure] is cleared unless passed.
  PayoutAccountFormState copyWith({
    PayoutAccountDraft? draft,
    IfscLookup? ifscLookup,
    Set<PayoutField>? visited,
    bool? isSubmitting,
    AppFailure? submitFailure,
  }) => PayoutAccountFormState(
    draft: draft ?? this.draft,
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
      draft: PayoutAccountDraft(
        holderName: payoutAccount.accountHolderName,
        ifsc: payoutAccount.ifsc,
        branch: BankBranch(ifsc: payoutAccount.ifsc, bankName: payoutAccount.bankName, branch: payoutAccount.branch),
      ),
      ifscLookup: IfscLookup.found,
    );
  }

  void editHolderName(String value) => _edit(PayoutField.holderName, value, (form) => form.copyWith(draft: form.draft.copyWith(holderName: value)));

  void editAccountNumber(String value) => _edit(PayoutField.accountNumber, value, (form) => form.copyWith(draft: form.draft.copyWith(accountNumber: value)));

  void editConfirmNumber(String value) => _edit(PayoutField.confirmNumber, value, (form) => form.copyWith(draft: form.draft.copyWith(confirmNumber: value)));

  /// The IFSC (already upper case) changed: the bank details are cleared
  /// and a well-formed IFSC is looked up.
  Future<void> editIfsc(String value) async {
    final form = state.value;
    if (form == null || value == form.draft.ifsc) return;
    final isWellFormed = PayoutAccountRules.ifscProblem(value) == null;
    _edit(
      PayoutField.ifsc,
      value,
      (form) => form.copyWith(
        draft: form.draft.copyWith(ifsc: value, clearBranch: true),
        ifscLookup: isWellFormed ? IfscLookup.loading : IfscLookup.idle,
      ),
    );
    if (!isWellFormed) return;
    final result = await ref.read(payoutRepositoryProvider).fetchBranch(value);
    if (!ref.mounted || state.value?.draft.ifsc != value) return;
    _update(
      (form) => switch (result) {
        Success(value: final bankBranch) => form.copyWith(
          draft: form.draft.copyWith(branch: bankBranch),
          ifscLookup: IfscLookup.found,
          submitFailure: form.submitFailure,
        ),
        Failure(failure: IfscNotFound()) => form.copyWith(ifscLookup: IfscLookup.notFound, submitFailure: form.submitFailure),
        Failure() => form.copyWith(ifscLookup: IfscLookup.failed, submitFailure: form.submitFailure),
      },
    );
  }

  /// Focus left [field]: its error shows from now on.
  void leave(PayoutField field) => _update((form) => form.copyWith(visited: {...form.visited, field}, submitFailure: form.submitFailure));

  /// Submits the details. True when the application is with the reviewers
  /// and the screen should open Under review. After a submit the state
  /// stays "submitting" so a late second tap cannot send again.
  Future<bool> submit() async {
    final form = state.value;
    if (form == null || !form.canSubmit) return false;
    state = AsyncData(form.copyWith(isSubmitting: true));
    final result = await ref.read(submitPayoutAccountProvider).call(form.draft);
    if (!ref.mounted) return false;
    switch (result) {
      case Failure(failure: IfscNotFound()):
        state = AsyncData(form.copyWith(draft: form.draft.copyWith(clearBranch: true), ifscLookup: IfscLookup.notFound));
        return false;
      case Failure(:final failure):
        state = AsyncData(form.copyWith(submitFailure: failure));
        return false;
      case Success():
        ref.read(kycProgressProvider.notifier).forget();
        return true;
    }
  }

  // A cleared field counts as visited, so "Enter …" shows at once.
  void _edit(PayoutField field, String value, PayoutAccountFormState Function(PayoutAccountFormState) change) => _update((form) {
    final changed = change(form);
    return value.isEmpty ? changed.copyWith(visited: {...changed.visited, field}) : changed;
  });

  void _update(PayoutAccountFormState Function(PayoutAccountFormState) change) {
    final form = state.value;
    if (form != null) state = AsyncData(change(form));
  }
}

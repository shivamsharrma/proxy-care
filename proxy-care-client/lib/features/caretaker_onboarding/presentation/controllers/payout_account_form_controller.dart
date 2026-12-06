import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// The Payout account text fields, for "show the error once the person
/// has left or cleared the field".
enum PayoutField {
  /// Account holder name.
  holderName,

  /// Account number.
  accountNumber,

  /// Re-enter account number.
  confirmNumber,

  /// IFSC.
  ifsc,
}

/// Where the IFSC lookup stands.
enum IfscLookup {
  /// Nothing looked up (no well-formed IFSC yet).
  idle,

  /// Looking up the entered IFSC.
  loading,

  /// The bank and branch are filled.
  found,

  /// No branch has this IFSC.
  notFound,

  /// The lookup failed for another reason.
  failed,
}

/// What the Payout account screen (C5) shows.
///
/// PII: holds the holder name and the account numbers. They live only in
/// this state, which is dropped when the screen closes; never log or
/// cache them.
final class PayoutAccountFormState {
  /// Creates the state.
  const PayoutAccountFormState({
    this.holderName = '',
    this.accountNumber = '',
    this.confirmNumber = '',
    this.ifsc = '',
    this.lookup = IfscLookup.idle,
    this.branch,
    this.visited = const {},
    this.isSubmitting = false,
    this.submitFailure,
  });

  /// The holder name as typed.
  final String holderName;

  /// The account number digits.
  final String accountNumber;

  /// The re-entered account number digits.
  final String confirmNumber;

  /// The IFSC, upper case.
  final String ifsc;

  /// Where the lookup of [ifsc] stands.
  final IfscLookup lookup;

  /// The bank and branch of [ifsc], once found.
  final BankBranch? branch;

  /// The fields the person has left or cleared: only these show errors.
  final Set<PayoutField> visited;

  /// Whether the details are being submitted.
  final bool isSubmitting;

  /// Why the last submit failed, or null.
  final AppFailure? submitFailure;

  /// The holder name error to show, or null.
  PersonNameProblem? get holderNameError => _shows(PayoutField.holderName) ? PayoutAccountRules.holderNameProblem(holderName) : null;

  /// The account number error to show, or null.
  AccountNumberProblem? get accountNumberError => _shows(PayoutField.accountNumber) ? PayoutAccountRules.accountNumberProblem(accountNumber) : null;

  /// The re-entered number error to show, or null.
  ConfirmAccountNumberProblem? get confirmNumberError => _shows(PayoutField.confirmNumber) ? PayoutAccountRules.confirmationProblem(accountNumber, confirmNumber) : null;

  /// The IFSC format error to show, or null.
  IfscProblem? get ifscError => _shows(PayoutField.ifsc) ? PayoutAccountRules.ifscProblem(ifsc) : null;

  /// Submit for review is enabled: every field valid and the bank details
  /// filled.
  bool get canSubmit =>
      PayoutAccountRules.holderNameProblem(holderName) == null &&
      PayoutAccountRules.accountNumberProblem(accountNumber) == null &&
      PayoutAccountRules.confirmationProblem(accountNumber, confirmNumber) == null &&
      lookup == IfscLookup.found &&
      !isSubmitting;

  /// The details to submit; only valid when [canSubmit].
  PayoutDetails toDetails() => PayoutDetails(
    accountHolderName: PersonName.normalize(holderName),
    accountNumber: accountNumber,
    ifsc: ifsc,
  );

  bool _shows(PayoutField field) => visited.contains(field);

  /// A copy with the given values changed; [submitFailure] is cleared
  /// unless passed.
  PayoutAccountFormState copyWith({
    String? holderName,
    String? accountNumber,
    String? confirmNumber,
    String? ifsc,
    IfscLookup? lookup,
    BankBranch? branch,
    bool clearBranch = false,
    Set<PayoutField>? visited,
    bool? isSubmitting,
    AppFailure? submitFailure,
  }) => PayoutAccountFormState(
    holderName: holderName ?? this.holderName,
    accountNumber: accountNumber ?? this.accountNumber,
    confirmNumber: confirmNumber ?? this.confirmNumber,
    ifsc: ifsc ?? this.ifsc,
    lookup: lookup ?? this.lookup,
    branch: clearBranch ? null : branch ?? this.branch,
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
    final saved = (await ref.read(payoutRepositoryProvider).load()).getOrThrow();
    if (saved == null || saved.status != BankCheckStatus.failed) return const PayoutAccountFormState();
    return PayoutAccountFormState(
      holderName: saved.accountHolderName,
      ifsc: saved.ifsc,
      lookup: IfscLookup.found,
      branch: BankBranch(ifsc: saved.ifsc, bankName: saved.bankName, branch: saved.branch),
    );
  }

  /// The holder name changed.
  void editHolderName(String value) => _edit(PayoutField.holderName, value, (form) => form.copyWith(holderName: value));

  /// The account number changed.
  void editAccountNumber(String value) => _edit(PayoutField.accountNumber, value, (form) => form.copyWith(accountNumber: value));

  /// The re-entered account number changed.
  void editConfirmNumber(String value) => _edit(PayoutField.confirmNumber, value, (form) => form.copyWith(confirmNumber: value));

  /// The IFSC (already upper case) changed: the bank details are cleared
  /// and a well-formed IFSC is looked up.
  Future<void> editIfsc(String value) async {
    final form = state.value;
    if (form == null || value == form.ifsc) return;
    final wellFormed = PayoutAccountRules.ifscProblem(value) == null;
    _edit(PayoutField.ifsc, value, (form) => form.copyWith(ifsc: value, clearBranch: true, lookup: wellFormed ? IfscLookup.loading : IfscLookup.idle));
    if (!wellFormed) return;
    final result = await ref.read(payoutRepositoryProvider).branchOf(value);
    if (!ref.mounted || state.value?.ifsc != value) return;
    _update(
      (form) => switch (result) {
        Success(value: final branch) => form.copyWith(lookup: IfscLookup.found, branch: branch, submitFailure: form.submitFailure),
        Failure(failure: NotFoundFailure(code: CaretakerErrorCodes.ifscNotFound)) => form.copyWith(lookup: IfscLookup.notFound, submitFailure: form.submitFailure),
        Failure() => form.copyWith(lookup: IfscLookup.failed, submitFailure: form.submitFailure),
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
    final result = await ref.read(submitPayoutAccountProvider).call(form.toDetails());
    if (!ref.mounted) return false;
    switch (result) {
      case Failure(failure: NotFoundFailure(code: CaretakerErrorCodes.ifscNotFound)):
        state = AsyncData(form.copyWith(lookup: IfscLookup.notFound, clearBranch: true));
        return false;
      case Failure(:final failure):
        state = AsyncData(form.copyWith(submitFailure: failure));
        return false;
      case Success():
        ref.read(kycProgressProvider.notifier).forget();
        ref.read(caretakerOnboardingRecorderProvider).reached(OnboardingDestination.underReview);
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

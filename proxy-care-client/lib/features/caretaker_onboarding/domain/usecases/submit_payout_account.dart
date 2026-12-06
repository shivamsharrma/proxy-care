import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account_draft.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/payout_repository.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';

/// C5 Submit for review: sends the bank details for the ₹1 test deposit, then moves the caretaker on to Under review.
///
/// A locked step means a check is already pending for an earlier submit
/// (a second tap, or a lost response), so it counts as submitted: the
/// deposit is never sent twice.
final class SubmitPayoutAccount {
  const SubmitPayoutAccount({required this.payoutRepository, required this.onboardingDestinationRecorder});

  final PayoutRepository payoutRepository;
  final OnboardingDestinationRecorder onboardingDestinationRecorder;

  /// Submits [payoutAccountDraft]; success means the application is with
  /// the reviewers. Fails with [IncompleteInput] while a field is invalid
  /// or no bank branch is found, and with `IfscNotFound` when no branch has
  /// the IFSC.
  Future<Result<void>> call(PayoutAccountDraft payoutAccountDraft) async {
    final payoutDetails = payoutAccountDraft.toPayoutDetails();
    if (payoutDetails == null) return const Failure(IncompleteInput());
    final submitted = await payoutRepository.savePayoutAccount(payoutDetails);
    switch (submitted) {
      case Success() || Failure(failure: KycStepLocked()):
        onboardingDestinationRecorder.reached(OnboardingDestination.underReview);
        return const Success(null);
      case Failure(:final failure):
        return Failure(failure);
    }
  }
}

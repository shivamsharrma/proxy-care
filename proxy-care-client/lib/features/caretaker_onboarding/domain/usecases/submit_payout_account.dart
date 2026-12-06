import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/payout_repository.dart';

/// C5 Submit for review: sends the bank details for the ₹1 test deposit.
///
/// A 409 `KYC_STEP_LOCKED` means a check is already pending for an earlier
/// submit (a second tap, or a lost response), so it counts as submitted:
/// the deposit is never sent twice.
final class SubmitPayoutAccount {
  /// Creates the use case over [payouts].
  const SubmitPayoutAccount(this.payouts);

  /// The payout account.
  final PayoutRepository payouts;

  /// Submits [details]; success means the application is with the
  /// reviewers.
  Future<Result<void>> call(PayoutDetails details) async {
    final submitted = await payouts.submit(details);
    return switch (submitted) {
      Success() => const Success(null),
      Failure(failure: ConflictFailure(code: CaretakerErrorCodes.kycStepLocked)) => const Success(null),
      Failure(:final failure) => Failure(failure),
    };
  }
}

import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';

/// The caretaker's payout account (C5) and IFSC lookups.
abstract interface class PayoutRepository {
  /// The bank and branch of [ifsc]. Fails with the not-found code
  /// `IFSC_NOT_FOUND` when no branch has it.
  Future<Result<BankBranch>> fetchBranch(String ifsc);

  /// The latest submitted account, or null when none was submitted.
  Future<Result<PayoutAccount?>> fetchPayoutAccount();

  /// Submits [payoutDetails] for the ₹1 test deposit.
  Future<Result<PayoutAccount>> savePayoutAccount(PayoutDetails payoutDetails);
}

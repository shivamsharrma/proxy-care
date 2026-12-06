import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/bank_branch.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/payout_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/datasources/caretaker_api.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/datasources/ifsc_api.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/caretaker_mappers.dart';

/// [PayoutRepository] over `/caretakers/me/payout-account` and `/ifsc`.
/// The account number is only sent; it is never kept or logged.
final class PayoutRepositoryImpl implements PayoutRepository {
  /// Creates the repository.
  const PayoutRepositoryImpl(this._caretakers, this._ifsc, {required this.errorReporter});

  final CaretakerApi _caretakers;
  final IfscApi _ifsc;

  /// Receives unexpected failures.
  final ErrorReporter errorReporter;

  @override
  Future<Result<BankBranch>> branchOf(String ifsc) => _guard(() async => (await _ifsc.fetchBranch(ifsc)).toEntity());

  @override
  Future<Result<PayoutAccount?>> load() async {
    final result = await _guard<PayoutAccount?>(() async => (await _caretakers.fetchPayoutAccount()).toEntity());
    return switch (result) {
      Failure(failure: NotFoundFailure(code: CaretakerErrorCodes.payoutAccountNotFound)) => const Success(null),
      _ => result,
    };
  }

  @override
  Future<Result<PayoutAccount>> submit(PayoutDetails details) => _guard(
    () async => (await _caretakers.savePayoutAccount(savePayoutAccountRequestOf(details))).toEntity(),
  );

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, errorReporter: errorReporter);
}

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
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/request/payout_details_request_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/response/bank_branch_response_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/response/payout_account_response_mapper.dart';

/// [PayoutRepository] over `/caretakers/me/payout-account` and `/ifsc`.
/// The account number is only sent; it is never kept or logged.
final class PayoutRepositoryImpl with GuardedRepository implements PayoutRepository {
  const PayoutRepositoryImpl(this.caretakerApi, this.ifscApi, {required this.errorReporter});

  final CaretakerApi caretakerApi;
  final IfscApi ifscApi;

  @override
  final ErrorReporter errorReporter;

  @override
  Future<Result<BankBranch>> fetchBranch(String ifsc) async => _ifscChecked(
    await guard(() async => (await ifscApi.fetchBranch(ifsc)).toEntity()),
  );

  @override
  Future<Result<PayoutAccount?>> fetchPayoutAccount() async {
    final payoutAccountResult = await guard<PayoutAccount?>(() async => (await caretakerApi.fetchPayoutAccount()).toEntity());
    return switch (payoutAccountResult) {
      Failure(failure: NotFoundFailure(code: CaretakerErrorCodes.payoutAccountNotFound)) => const Success(null),
      _ => payoutAccountResult,
    };
  }

  @override
  Future<Result<PayoutAccount>> savePayoutAccount(PayoutDetails payoutDetails) async {
    final savePayoutAccountResult = await guard(() async => (await caretakerApi.savePayoutAccount(payoutDetails.toSavePayoutAccountRequest())).toEntity());
    return switch (savePayoutAccountResult) {
      Failure(failure: ConflictFailure(code: CaretakerErrorCodes.kycStepLocked)) => const Failure(KycStepLocked()),
      _ => _ifscChecked(savePayoutAccountResult),
    };
  }

  static Result<T> _ifscChecked<T>(Result<T> repositoryResult) => switch (repositoryResult) {
    Failure(failure: NotFoundFailure(code: CaretakerErrorCodes.ifscNotFound)) => const Failure(IfscNotFound()),
    _ => repositoryResult,
  };
}

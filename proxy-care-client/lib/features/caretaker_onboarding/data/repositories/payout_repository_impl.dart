import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/repository_guard.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/bank_branch.dart';
import '../../domain/entities/payout_account.dart';
import '../../domain/failures/caretaker_onboarding_failures.dart';
import '../../domain/repositories/payout_repository.dart';
import '../datasources/caretaker_api.dart';
import '../datasources/ifsc_api.dart';
import '../mappers/caretaker_mappers.dart';

/// [PayoutRepository] over `/caretakers/me/payout-account` and `/ifsc`.
/// The account number is only sent; it is never kept or logged.
final class PayoutRepositoryImpl implements PayoutRepository {
  /// Creates the repository.
  const PayoutRepositoryImpl(this._caretakers, this._ifsc, {required this.mapper, this.reporter});

  final CaretakerApi _caretakers;
  final IfscApi _ifsc;

  /// Maps transport errors.
  final ErrorMapper mapper;

  /// Receives unexpected failures.
  final ErrorReporter? reporter;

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

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, mapper: mapper, reporter: reporter);
}

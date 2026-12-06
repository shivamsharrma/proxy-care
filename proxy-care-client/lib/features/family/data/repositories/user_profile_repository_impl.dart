import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/failures/app_user_error_codes.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';
import 'package:proxy_care_client/features/family/data/datasources/app_user_api.dart';
import 'package:proxy_care_client/features/family/data/mappers/app_user_mappers.dart';

/// [UserProfileRepository] over `GET`, `POST` and `PUT /users/me`.
final class UserProfileRepositoryImpl implements UserProfileRepository {
  /// Creates the repository.
  const UserProfileRepositoryImpl(this._api, {required this.errorReporter});

  final AppUserApi _api;

  /// Receives unexpected failures.
  final ErrorReporter errorReporter;

  @override
  Future<Result<UserProfile?>> load() async {
    final result = await _guard<UserProfile?>(() async => (await _api.fetchMine()).toEntity());
    return switch (result) {
      Failure(failure: NotFoundFailure(code: AppUserErrorCodes.appUserNotFound)) => const Success(null),
      _ => result,
    };
  }

  @override
  Future<Result<UserProfile>> create(UserProfile profile) => _guard(() async => (await _api.create(saveAppUserRequestOf(profile))).toEntity());

  @override
  Future<Result<UserProfile>> update(UserProfile profile) => _guard(() async => (await _api.update(saveAppUserRequestOf(profile))).toEntity());

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, errorReporter: errorReporter);
}

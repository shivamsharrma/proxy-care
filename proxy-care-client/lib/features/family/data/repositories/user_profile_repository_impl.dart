import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/repository_guard.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/failures/app_user_error_codes.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/app_user_api.dart';
import '../mappers/app_user_mappers.dart';

/// [UserProfileRepository] over `GET`, `POST` and `PUT /users/me`.
final class UserProfileRepositoryImpl implements UserProfileRepository {
  /// Creates the repository.
  const UserProfileRepositoryImpl(this._api, {required this.mapper, this.reporter});

  final AppUserApi _api;

  /// Maps transport errors.
  final ErrorMapper mapper;

  /// Receives unexpected failures.
  final ErrorReporter? reporter;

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

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, mapper: mapper, reporter: reporter);
}

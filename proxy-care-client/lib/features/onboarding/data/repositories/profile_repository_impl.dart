import '../../../../core/auth/authorization/authorization.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/repository_guard.dart';
import '../../../../shared/models/app_language.dart';
import '../../../../shared/models/result.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_api.dart';
import '../mappers/profile_mappers.dart';

/// [ProfileRepository] over `PUT /profile/me`.
final class ProfileRepositoryImpl implements ProfileRepository {
  /// Creates the repository.
  const ProfileRepositoryImpl(this._api, {required this.mapper, this.reporter});

  final ProfileApi _api;

  /// Maps transport errors.
  final ErrorMapper mapper;

  /// Receives unexpected failures.
  final ErrorReporter? reporter;

  @override
  Future<Result<void>> registerRole(Role role, AppLanguage language) => guardResult(
    () => _api.updateMine(profileUpdateRequestOf(role, language)),
    mapper: mapper,
    reporter: reporter,
  );
}

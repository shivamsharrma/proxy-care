import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/profile_repository.dart';
import 'package:proxy_care_client/features/onboarding/data/datasources/profile_api.dart';
import 'package:proxy_care_client/features/onboarding/data/mappers/profile_mappers.dart';

/// [ProfileRepository] over `PUT /profile/me`.
final class ProfileRepositoryImpl implements ProfileRepository {
  /// Creates the repository.
  const ProfileRepositoryImpl(this._api, {required this.errorReporter});

  final ProfileApi _api;

  /// Receives unexpected failures.
  final ErrorReporter errorReporter;

  @override
  Future<Result<void>> registerRole(Role role, AppLanguage language) => guardResult(
    () => _api.updateMine(profileUpdateRequestOf(role, language)),
    errorReporter: errorReporter,
  );
}

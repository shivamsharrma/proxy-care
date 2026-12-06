import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/profile_repository.dart';
import 'package:proxy_care_client/features/onboarding/data/datasources/profile_api.dart';
import 'package:proxy_care_client/features/onboarding/data/mappers/request/profile_update_request_mapper.dart';

/// [ProfileRepository] over `PUT /profile/me`.
final class ProfileRepositoryImpl with GuardedRepository implements ProfileRepository {
  const ProfileRepositoryImpl(this.profileApi, {required this.errorReporter});

  final ProfileApi profileApi;

  @override
  final ErrorReporter errorReporter;

  @override
  Future<Result<void>> updateProfile(Role role, AppLanguage language) => guard(() => profileApi.updateProfile(role.toProfileUpdateRequest(language)));
}

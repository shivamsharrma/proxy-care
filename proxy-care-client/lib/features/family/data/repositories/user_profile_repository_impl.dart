import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/failures/app_user_error_codes.dart';
import 'package:proxy_care_client/features/family/domain/failures/user_profile_failures.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';
import 'package:proxy_care_client/features/family/data/datasources/app_user_api.dart';
import 'package:proxy_care_client/features/family/data/mappers/request/user_profile_request_mapper.dart';
import 'package:proxy_care_client/features/family/data/mappers/response/app_user_response_mapper.dart';

/// [UserProfileRepository] over `GET`, `POST` and `PUT /users/me`.
final class UserProfileRepositoryImpl with GuardedRepository implements UserProfileRepository {
  const UserProfileRepositoryImpl(this.appUserApi, {required this.errorReporter});

  final AppUserApi appUserApi;

  @override
  final ErrorReporter errorReporter;

  @override
  Future<Result<UserProfile?>> fetchUserProfile() async {
    final fetchUserProfileResult = await guard<UserProfile?>(() async => (await appUserApi.fetchUserProfile()).toEntity());
    return switch (fetchUserProfileResult) {
      Failure(failure: NotFoundFailure(code: AppUserErrorCodes.appUserNotFound)) => const Success(null),
      _ => fetchUserProfileResult,
    };
  }

  @override
  Future<Result<UserProfile>> createUserProfile(UserProfile userProfile) async {
    final createUserProfileResult = await guard(() async => (await appUserApi.createUserProfile(userProfile.toSaveAppUserRequest())).toEntity());
    return switch (createUserProfileResult) {
      Failure(failure: ConflictFailure(code: AppUserErrorCodes.appUserAlreadyExists)) => const Failure(UserProfileAlreadyExists()),
      _ => createUserProfileResult,
    };
  }

  @override
  Future<Result<UserProfile>> updateUserProfile(UserProfile userProfile) => guard(
    () async => (await appUserApi.updateUserProfile(userProfile.toSaveAppUserRequest())).toEntity(),
  );
}

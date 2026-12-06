import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/failures/app_user_error_codes.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';

/// Saves the User's own details (04), keeping the family members already
/// linked: the first save creates the profile with no family members, a
/// later one replaces the details.
final class SaveUserProfile {
  /// Creates the use case over [profiles].
  const SaveUserProfile(this.profiles);

  /// The User app profile.
  final UserProfileRepository profiles;

  /// Saves [details] (its own patients are ignored) and returns the saved
  /// profile.
  Future<Result<UserProfile>> call(UserProfile details) async {
    final saved = await profiles.load();
    return switch (saved) {
      Failure(:final failure) => Failure(failure),
      Success(value: null) => _create(details),
      Success(value: final UserProfile current) => _update(details, keeping: current),
    };
  }

  Future<Result<UserProfile>> _create(UserProfile details) async {
    final created = await profiles.create(details.withPatients(const []));
    if (!_alreadyExists(created)) return created;
    final saved = await profiles.load();
    return switch (saved) {
      Success(value: final UserProfile current) => _update(details, keeping: current),
      _ => created,
    };
  }

  Future<Result<UserProfile>> _update(UserProfile details, {required UserProfile keeping}) => profiles.update(details.withPatients(keeping.patients));

  static bool _alreadyExists(Result<UserProfile> result) => switch (result) {
    Failure(failure: ConflictFailure(code: AppUserErrorCodes.appUserAlreadyExists)) => true,
    _ => false,
  };
}

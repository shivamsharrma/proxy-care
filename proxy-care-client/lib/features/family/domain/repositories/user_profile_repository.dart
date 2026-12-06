import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';

/// The signed-in person's User app profile and family members
/// (`/users/me`).
abstract interface class UserProfileRepository {
  /// The profile, or null when none has been saved yet.
  Future<Result<UserProfile?>> load();

  /// Saves [profile] as the first profile. Fails with a conflict
  /// (`APP_USER_ALREADY_EXISTS`) when one exists.
  Future<Result<UserProfile>> create(UserProfile profile);

  /// Replaces the saved profile with [profile]: a patient with an id is
  /// edited, one without is added, one left out is removed.
  Future<Result<UserProfile>> update(UserProfile profile);
}

import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/models/result.dart';

/// The signed-in person's account profile (shared by both apps).
abstract interface class ProfileRepository {
  /// Creates the profile, or adds [role] to it (a number may hold both
  /// roles), and saves [language] as the preferred language. Idempotent.
  Future<Result<void>> updateProfile(Role role, AppLanguage language);
}

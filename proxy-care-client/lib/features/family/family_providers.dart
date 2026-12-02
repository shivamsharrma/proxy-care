import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/error_providers.dart';
import '../../core/di/network_providers.dart';
import '../onboarding/domain/repositories/onboarding_destination_recorder.dart';
import '../onboarding/domain/repositories/role_onboarding_progress.dart';
import 'data/datasources/app_user_api.dart';
import 'data/repositories/user_profile_repository_impl.dart';
import 'domain/repositories/user_profile_repository.dart';
import 'domain/usecases/save_family_member.dart';
import 'domain/usecases/save_user_profile.dart';
import 'domain/usecases/user_onboarding_progress.dart';

/// `/users/me`.
final appUserApiProvider = Provider<AppUserApi>(
  (ref) => AppUserApi(
    ref.watch(dioProvider),
    errorLogger: ref.watch(parseErrorLoggerProvider),
  ),
);

/// The User app profile.
final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => UserProfileRepositoryImpl(
    ref.watch(appUserApiProvider),
    mapper: ref.watch(errorMapperProvider),
    reporter: ref.watch(errorReporterProvider),
  ),
);

/// The User app's onboarding progress, used by the shared session start.
final userOnboardingProgressProvider = Provider<RoleOnboardingProgress>(
  (ref) => UserOnboardingProgress(ref.watch(userProfileRepositoryProvider)),
);

/// Saves the User's own details (04).
final saveUserProfileProvider = Provider<SaveUserProfile>(
  (ref) => SaveUserProfile(ref.watch(userProfileRepositoryProvider)),
);

/// Adds or edits one family member (05).
final saveFamilyMemberProvider = Provider<SaveFamilyMember>(
  (ref) => SaveFamilyMember(ref.watch(userProfileRepositoryProvider)),
);

/// Moves the person on in the shared onboarding after a step is saved. No
/// default: the User app wires in the onboarding feature's recorder
/// (`onboardingOverridesFor` in `lib/app_routes.dart`).
final familyOnboardingRecorderProvider = Provider<OnboardingDestinationRecorder>(
  (ref) => throw UnimplementedError('familyOnboardingRecorderProvider is overridden per app.'),
);

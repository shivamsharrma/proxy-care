import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/error_providers.dart';
import 'package:proxy_care_client/core/di/network_providers.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/family/data/datasources/app_user_api.dart';
import 'package:proxy_care_client/features/family/data/repositories/user_profile_repository_impl.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';
import 'package:proxy_care_client/features/family/domain/usecases/save_family_member.dart';
import 'package:proxy_care_client/features/family/domain/usecases/save_user_profile.dart';
import 'package:proxy_care_client/features/family/domain/usecases/user_onboarding_progress.dart';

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
    errorReporter: ref.watch(errorReporterProvider),
  ),
);

/// The User app's onboarding progress, used by the shared session start.
final userOnboardingProgressProvider = Provider<RoleOnboardingProgress>(
  (ref) => UserOnboardingProgress(ref.watch(userProfileRepositoryProvider)),
);

/// Saves the User's own details (04).
final saveUserProfileProvider = Provider<SaveUserProfile>(
  (ref) => SaveUserProfile(
    userProfileRepository: ref.watch(userProfileRepositoryProvider),
    onboardingDestinationRecorder: ref.watch(familyOnboardingRecorderProvider),
  ),
);

/// Adds or edits one family member (05).
final saveFamilyMemberProvider = Provider<SaveFamilyMember>(
  (ref) => SaveFamilyMember(
    userProfileRepository: ref.watch(userProfileRepositoryProvider),
    onboardingDestinationRecorder: ref.watch(familyOnboardingRecorderProvider),
  ),
);

/// Moves the person on in the shared onboarding after a step is saved. No
/// default: the User app wires in the onboarding feature's recorder
/// (`onboardingOverridesFor` in `lib/app_routes.dart`).
final familyOnboardingRecorderProvider = Provider<OnboardingDestinationRecorder>(
  (ref) => throw UnimplementedError('familyOnboardingRecorderProvider is overridden per app.'),
);

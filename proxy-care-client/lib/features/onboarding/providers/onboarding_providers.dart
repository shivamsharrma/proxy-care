import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/core/di/config_providers.dart';
import 'package:proxy_care_client/core/di/error_providers.dart';
import 'package:proxy_care_client/core/di/network_providers.dart';
import 'package:proxy_care_client/core/router/route_guard_contribution.dart';
import 'package:proxy_care_client/features/onboarding/data/datasources/profile_api.dart';
import 'package:proxy_care_client/features/onboarding/data/repositories/phone_sign_in_repository_impl.dart';
import 'package:proxy_care_client/features/onboarding/data/repositories/profile_repository_impl.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/phone_sign_in_repository.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/profile_repository.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/onboarding/domain/usecases/start_session.dart';
import 'package:proxy_care_client/features/onboarding/guards/onboarding_guard.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_journey.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/onboarding_destination_controller.dart';

/// SMS one-time-code sign-in.
final phoneSignInRepositoryProvider = Provider<PhoneSignInRepository>(
  (ref) => PhoneSignInRepositoryImpl(ref.watch(phoneOtpSignInProvider)),
);

/// `/profile/me`.
final profileApiProvider = Provider<ProfileApi>(
  (ref) => ProfileApi(
    ref.watch(dioProvider),
    errorLogger: ref.watch(parseErrorLoggerProvider),
  ),
);

/// The account profile (role and language registration).
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(
    ref.watch(profileApiProvider),
    errorReporter: ref.watch(errorReporterProvider),
  ),
);

/// This app's onboarding progress. No default: each app overrides it with
/// its own (`onboardingOverridesFor` in `lib/app_routes.dart`).
final roleOnboardingProgressProvider = Provider<RoleOnboardingProgress>(
  (ref) => throw UnimplementedError('roleOnboardingProgressProvider is overridden per app.'),
);

/// This app's onboarding screens in order. No default: each app overrides
/// it (`onboardingOverridesFor` in `lib/app_routes.dart`).
final onboardingJourneyProvider = Provider<OnboardingJourney>(
  (ref) => throw UnimplementedError('onboardingJourneyProvider is overridden per app.'),
);

/// Registers this app's role and finds where the person continues.
final startSessionProvider = Provider<StartSession>(
  (ref) => StartSession(
    profileRepository: ref.watch(profileRepositoryProvider),
    roleOnboardingProgress: ref.watch(roleOnboardingProgressProvider),
    role: ref.watch(appVariantProvider).role,
  ),
);

/// Moves the person on in onboarding when an app's onboarding step is
/// saved (wired into each app's own screens in `lib/app_routes.dart`).
final onboardingDestinationRecorderProvider = Provider<OnboardingDestinationRecorder>(
  (ref) => ref.watch(onboardingDestinationProvider.notifier),
);

/// The onboarding guard for the router, re-run whenever the destination
/// changes. Installed by overriding `routeGuardContributionProvider`.
final onboardingGuardContributionProvider = Provider<RouteGuardContribution>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(onboardingDestinationProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  return RouteGuardContribution(
    guards: [
      OnboardingGuard(
        onboardingJourney: ref.watch(onboardingJourneyProvider),
        destination: () => ref.read(onboardingDestinationProvider),
        sessionLocation: OnboardingRoutes.session.path,
        welcomeLocation: OnboardingRoutes.welcome.path,
      ),
    ],
    refresh: refresh,
  );
});

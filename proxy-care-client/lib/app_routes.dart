import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'core/config/app_variant.dart';
import 'core/config/env.dart';
import 'core/di/router_providers.dart';
import 'core/router/route_guard_contribution.dart';
import 'core/router/route_module.dart';
import 'features/caretaker_onboarding/providers/caretaker_onboarding_providers.dart';
import 'features/caretaker_onboarding/routes/caretaker_onboarding_route_module.dart';
import 'features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'features/family/providers/family_providers.dart';
import 'features/family/routes/family_route_module.dart';
import 'features/family/routes/family_routes.dart';
import 'features/onboarding/domain/entities/onboarding_destination.dart';
import 'features/onboarding/routes/onboarding_journey.dart';
import 'features/onboarding/providers/onboarding_providers.dart';
import 'features/onboarding/routes/onboarding_route_module.dart';
import 'features/onboarding/routes/onboarding_routes.dart';
import 'features/widget_showcase/routes/widget_showcase_routes.dart';

// These lists are the only place that names features: add one entry per
// feature (for example `BookingsRoutes()` from
// `features/bookings/bookings_routes.dart`) to the list of every app that
// shows it. The routes themselves stay in the feature.

/// Route modules both apps register.
const List<RouteModule> _sharedRouteModules = [OnboardingRouteModule()];

/// Route modules only the User app registers.
const List<RouteModule> _userRouteModules = [FamilyRouteModule()];

/// Route modules only the Caretaker app registers.
const List<RouteModule> _caretakerRouteModules = [CaretakerOnboardingRouteModule()];

/// Every feature route module of the [variant] app, in registration order.
///
/// Each app registers only its own routes. This is a UX boundary, not a
/// security one: the server checks roles.
List<RouteModule> appRouteModulesFor(AppVariant variant) => [
  ..._sharedRouteModules,
  ...switch (variant) {
    AppVariant.user => _userRouteModules,
    AppVariant.caretaker => _caretakerRouteModules,
  },
];

/// The development-only route modules [env] enables: the widget showcase
/// when the build enables it (see `WidgetShowcaseRoutes.isEnabled`).
List<RouteModule> enabledRouteModules(Env env) => [
  if (WidgetShowcaseRoutes.isEnabled(env)) const WidgetShowcaseRoutes(),
];

/// Everything the [variant] app built with [env] registers:
/// [appRouteModulesFor] plus [enabledRouteModules].
List<RouteModule> routeModulesFor(AppVariant variant, Env env) => [
  ...appRouteModulesFor(variant),
  ...enabledRouteModules(env),
];

/// The User app's onboarding screens, in order.
final OnboardingJourney userOnboardingJourney = OnboardingJourney({
  OnboardingDestination.userProfile: FamilyRoutes.profile.fullPath,
  OnboardingDestination.addFamilyMember: FamilyRoutes.addMember.fullPath,
  OnboardingDestination.userHome: FamilyRoutes.home.fullPath,
});

/// The Caretaker app's onboarding screens, in order. A caretaker under
/// review may visit Home ("Go to home" on C6).
final OnboardingJourney caretakerOnboardingJourney = OnboardingJourney(
  {
    OnboardingDestination.kycChecklist: CaretakerOnboardingRoutes.checklist.fullPath,
    OnboardingDestination.underReview: CaretakerOnboardingRoutes.underReview.fullPath,
    OnboardingDestination.caretakerHome: CaretakerOnboardingRoutes.home.fullPath,
  },
  openEarly: {
    OnboardingDestination.underReview: {OnboardingDestination.caretakerHome},
  },
);

/// Wires the shared onboarding flow into the [variant] app: the app starts
/// on Welcome, signed-in people pass through the session start, the
/// onboarding guard keeps them on their path, and the app's own progress
/// and screens decide where they continue.
List<Override> onboardingOverridesFor(AppVariant variant) => [
  routerOptionsProvider.overrideWithValue(OnboardingRoutes.routerOptions),
  ...switch (variant) {
    AppVariant.user => [
      routeGuardContributionProvider.overrideWith((ref) => ref.watch(onboardingGuardContributionProvider)),
      onboardingJourneyProvider.overrideWithValue(userOnboardingJourney),
      roleOnboardingProgressProvider.overrideWith((ref) => ref.watch(userOnboardingProgressProvider)),
      familyOnboardingRecorderProvider.overrideWith((ref) => ref.watch(onboardingDestinationRecorderProvider)),
    ],
    AppVariant.caretaker => [
      routeGuardContributionProvider.overrideWith(
        (ref) => _combined(ref.watch(onboardingGuardContributionProvider), ref.watch(kycStepGuardContributionProvider)),
      ),
      onboardingJourneyProvider.overrideWithValue(caretakerOnboardingJourney),
      roleOnboardingProgressProvider.overrideWith((ref) => ref.watch(caretakerOnboardingProgressProvider)),
      caretakerOnboardingRecorderProvider.overrideWith((ref) => ref.watch(onboardingDestinationRecorderProvider)),
    ],
  },
];

/// [first]'s guards, then [second]'s, re-run when either's inputs change.
RouteGuardContribution _combined(RouteGuardContribution first, RouteGuardContribution second) => RouteGuardContribution(
  guards: [...first.guards, ...second.guards],
  refresh: Listenable.merge([first.refresh, second.refresh]),
);

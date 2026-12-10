import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/router/intended_destination.dart';
import 'package:proxy_care_client/core/router/route_guards.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_journey.dart';

/// Keeps a signed-in person on their onboarding path. Pure: it reads the
/// destination when asked and never navigates itself.
///
/// - Until the session has started (no destination yet), every location
///   goes to [sessionLocation], which finds the destination, carrying the
///   requested location in `from`.
/// - A journey screen ahead of the destination (a deep link to Home
///   without a family member, a later KYC step) goes to the destination.
/// - An unknown location (including the other app's screens, which this
///   app does not register) goes to the destination; signed out, to
///   [welcomeLocation].
///
/// A UX boundary only: the server checks every role and step.
final class OnboardingGuard implements RouteGuard {
  const OnboardingGuard({
    required this.onboardingJourney,
    required this.destination,
    required this.sessionLocation,
    required this.welcomeLocation,
  });

  final OnboardingJourney onboardingJourney;

  /// Where the signed-in person continues, or null before the session has
  /// started.
  final OnboardingDestination? Function() destination;

  /// The screen that starts the session.
  final String sessionLocation;

  /// Where a signed-out person lands.
  final String welcomeLocation;

  @override
  String? redirect(RouteRequest request) {
    if (request.authentication is! Authenticated) {
      return request.isUnmatched ? welcomeLocation : null;
    }
    final path = request.uri.path;
    final reachedDestination = destination();
    if (reachedDestination == null) return _startSession(request, path);
    final reachedLocation = onboardingJourney.locationOf(reachedDestination);
    if (request.isUnmatched || onboardingJourney.isAhead(path, reachedDestination)) return reachedLocation;
    return null;
  }

  String? _startSession(RouteRequest request, String path) {
    if (path == sessionLocation) return null;
    if (request.isUnmatched) return sessionLocation;
    return IntendedDestination.attach(sessionLocation, intended: request.location);
  }
}

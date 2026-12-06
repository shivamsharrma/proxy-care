import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/router/intended_destination.dart';
import 'package:proxy_care_client/core/router/redirect_destinations.dart';
import 'package:proxy_care_client/core/router/route_access.dart';
import 'package:proxy_care_client/core/router/route_conventions.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/core/router/router_options.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/session_start_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/verify_otp_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/welcome_screen.dart';

/// The shared onboarding routes (both apps). No PII travels in a route:
/// the phone number stays in memory.
abstract final class OnboardingRoutes {
  /// 01 Welcome. Where a signed-out person lands.
  static const welcome = RouteDefinition(
    name: 'onboarding.welcome',
    path: '/welcome',
    access: GuestOnlyAccess(),
  );

  /// 02 Mobile number. Where an expired session goes.
  static const mobileNumber = RouteDefinition(
    name: 'onboarding.mobileNumber',
    path: '/sign-in/mobile',
    access: GuestOnlyAccess(),
  );

  /// 03 Verify OTP.
  static const verifyOtp = RouteDefinition(
    name: 'onboarding.verifyOtp',
    path: '/sign-in/verify',
    access: GuestOnlyAccess(),
  );

  /// Starts a signed-in session and sends the person on to where they
  /// left off. Where a signed-in person goes from the sign-in screens.
  static const session = RouteDefinition(
    name: 'onboarding.session',
    path: '/session',
    access: AuthenticatedAccess(),
  );

  /// The router settings of an app that starts with this flow.
  static final routerOptions = RouterOptions(
    initialLocation: welcome.path,
    destinations: RedirectDestinations(
      signIn: welcome.path,
      sessionExpired: mobileNumber.path,
      home: session.path,
    ),
  );

  /// Whether [path] is one of these routes. Never a place to resume after
  /// sign-in: it would lead back into the sign-in flow.
  static bool isOnboardingPath(String path) => [welcome, mobileNumber, verifyOtp, session].any((route) => route.fullPath == path);

  /// [route]'s location, carrying the interrupted location [from] (the
  /// router's `from` parameter) when there is one, so sign-in can resume
  /// there.
  static String locationWithFrom(RouteDefinition route, String? from) {
    final location = route.location();
    return from == null ? location : IntendedDestination.attach(location, intended: from);
  }
}

/// The shared onboarding screens: Welcome, Mobile number, Verify OTP and
/// the session start.
final class OnboardingRouteModule extends RouteModule {
  /// Creates the module.
  const OnboardingRouteModule();

  @override
  String get name => 'onboarding';

  @override
  List<RouteBase> buildRoutes(RouteBuildContext context) => [
    OnboardingRoutes.welcome.route(builder: (_, state) => WelcomeScreen(from: IntendedDestination.of(state.uri))),
    OnboardingRoutes.mobileNumber.route(
      builder: (_, state) => MobileNumberScreen(
        from: IntendedDestination.of(state.uri),
        sessionExpired: state.uri.queryParameters[RouterQueryKeys.reason] == RouterRedirectReason.sessionExpired,
      ),
    ),
    OnboardingRoutes.verifyOtp.route(builder: (_, state) => VerifyOtpScreen(from: IntendedDestination.of(state.uri))),
    OnboardingRoutes.session.route(builder: (_, state) => SessionStartScreen(from: IntendedDestination.of(state.uri))),
  ];
}

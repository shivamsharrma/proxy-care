import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/router/intended_destination.dart';
import 'package:proxy_care_client/core/router/route_conventions.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/session_start_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/verify_otp_screen.dart';
import 'package:proxy_care_client/features/onboarding/presentation/screens/welcome_screen.dart';

/// The shared onboarding screens: Welcome, Mobile number, Verify OTP and
/// the session start.
final class OnboardingRouteModule extends RouteModule {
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

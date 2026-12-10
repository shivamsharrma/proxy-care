import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/basic_information_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/caretaker_placeholder_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/kyc_checklist_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/payout_account_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/photo_identity_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/under_review_screen.dart';

/// The Caretaker app's onboarding screens and the home placeholder.
final class CaretakerOnboardingRouteModule extends RouteModule {
  const CaretakerOnboardingRouteModule();

  @override
  String get name => 'caretakerOnboarding';

  @override
  List<RouteBase> buildRoutes(RouteBuildContext context) => [
    CaretakerOnboardingRoutes.checklist.route(builder: (_, _) => const KycChecklistScreen()),
    CaretakerOnboardingRoutes.basicInformation.route(builder: (_, _) => const BasicInformationScreen()),
    CaretakerOnboardingRoutes.photoIdentity.route(builder: (_, _) => const PhotoIdentityScreen()),
    CaretakerOnboardingRoutes.payoutAccount.route(builder: (_, _) => const PayoutAccountScreen()),
    CaretakerOnboardingRoutes.underReview.route(builder: (_, _) => const UnderReviewScreen()),
    CaretakerOnboardingRoutes.home.route(
      builder: (context, _) => CaretakerPlaceholderScreen(title: AppLocalizations.of(context).caretakerHomePlaceholderTitle),
    ),
  ];
}

import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/features/family/routes/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_linked_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_member_form_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_placeholder_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/user_profile_screen.dart';

/// The User app's onboarding screens and the home placeholder.
final class FamilyRouteModule extends RouteModule {
  const FamilyRouteModule();

  @override
  String get name => 'family';

  @override
  List<RouteBase> buildRoutes(RouteBuildContext context) => [
    FamilyRoutes.profile.route(builder: (_, _) => const UserProfileScreen()),
    FamilyRoutes.addMember.route(builder: (_, _) => const FamilyMemberFormScreen()),
    FamilyRoutes.editMember.route(
      builder: (_, state) => FamilyMemberFormScreen(patientId: state.requirePathParameter('patientId')),
    ),
    FamilyRoutes.familyLinked.route(builder: (_, _) => const FamilyLinkedScreen()),
    FamilyRoutes.home.route(
      builder: (context, _) => FamilyPlaceholderScreen(title: AppLocalizations.of(context).familyHomePlaceholderTitle),
    ),
  ];
}

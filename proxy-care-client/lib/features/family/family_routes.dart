import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/router/route_access.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_linked_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_member_form_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/family_placeholder_screen.dart';
import 'package:proxy_care_client/features/family/presentation/screens/user_profile_screen.dart';

/// The User app's onboarding and home routes. Only a patient id (a UUID)
/// ever travels in a path; names, mobiles and addresses never do.
abstract final class FamilyRoutes {
  /// 04 User profile.
  static const profile = RouteDefinition(
    name: 'family.profile',
    path: '/onboarding/profile',
    access: AuthenticatedAccess(),
  );

  /// 05 Add family member (a new one).
  static const addMember = RouteDefinition(
    name: 'family.addMember',
    path: '/onboarding/family/new',
    access: AuthenticatedAccess(),
  );

  /// 05 Add family member, editing the linked member `:patientId`.
  static const editMember = RouteDefinition(
    name: 'family.editMember',
    path: '/onboarding/family/:patientId/edit',
    access: AuthenticatedAccess(),
  );

  /// 06 Family linked.
  static const familyLinked = RouteDefinition(
    name: 'family.linked',
    path: '/onboarding/family',
    access: AuthenticatedAccess(),
  );

  /// B1 Home (owned by `service-booking` later).
  static const home = RouteDefinition(
    name: 'family.home',
    path: '/home',
    access: AuthenticatedAccess(),
  );

  /// The edit form's location for the member [patientId].
  static String editMemberLocation(String patientId) => editMember.location(pathParameters: {'patientId': patientId});
}

/// The User app's onboarding screens and the home placeholder.
final class FamilyRouteModule extends RouteModule {
  /// Creates the module.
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

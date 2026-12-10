import 'package:proxy_care_client/core/router/route_access.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';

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

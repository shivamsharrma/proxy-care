import 'package:flutter/foundation.dart';

import 'route_guards.dart';

/// Guards a feature adds to the router, run after the core guards
/// (deep link, authentication, authorization), in order.
///
/// Guards are pure and read their inputs when asked; [refresh] must fire
/// whenever those inputs change so the router runs its guards again.
final class RouteGuardContribution {
  /// Creates a contribution.
  const RouteGuardContribution({this.guards = const [], this.refresh});

  /// No extra guards.
  static const none = RouteGuardContribution();

  /// The extra guards, in order.
  final List<RouteGuard> guards;

  /// Fires when the guards' inputs change; null when they never do.
  final Listenable? refresh;
}

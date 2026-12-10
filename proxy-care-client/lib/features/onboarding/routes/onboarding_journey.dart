import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';

/// This app's onboarding destinations in order, each with the location of
/// its screen. The User and Caretaker apps each have their own (composed
/// in `lib/app_routes.dart`). Pure Dart.
final class OnboardingJourney {
  /// Creates the journey from [locations], in the order a person goes
  /// through them; the last is the app's home.
  /// [openEarly] names later destinations a person may already open from
  /// a given one (a caretaker under review may visit Home).
  const OnboardingJourney(this.locations, {this.openEarly = const {}});

  /// Each destination's location (a path without query), in order.
  final Map<OnboardingDestination, String> locations;

  /// For a destination, the later destinations that are open from it.
  final Map<OnboardingDestination, Set<OnboardingDestination>> openEarly;

  /// The location of [destination]'s screen.
  String locationOf(OnboardingDestination destination) {
    final location = locations[destination];
    if (location == null) {
      throw ArgumentError.value(destination, 'destination', 'not part of this app');
    }
    return location;
  }

  /// Whether [path] is a screen of this journey that comes after
  /// [destination] (or one of its sub-screens), so a person who has only
  /// reached [destination] may not open it yet.
  bool isAhead(String path, OnboardingDestination destination) {
    final destinationOrder = locations.keys.toList();
    final pathPosition = _positionOf(path);
    final reachedPosition = destinationOrder.indexOf(destination);
    if (pathPosition == null || reachedPosition < 0 || pathPosition <= reachedPosition) return false;
    return !(openEarly[destination]?.contains(destinationOrder[pathPosition]) ?? false);
  }

  int? _positionOf(String path) {
    final journeyLocations = locations.values.toList();
    for (var locationIndex = 0; locationIndex < journeyLocations.length; locationIndex++) {
      if (path == journeyLocations[locationIndex] || path.startsWith('${journeyLocations[locationIndex]}/')) return locationIndex;
    }
    return null;
  }
}

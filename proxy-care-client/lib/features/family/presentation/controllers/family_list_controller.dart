import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/providers/family_providers.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';

/// The family members shown on Family linked (06), in the order added.
/// Loaded each time the screen opens; retry with `ref.invalidate`.
final familyListProvider = AsyncNotifierProvider.autoDispose<FamilyListController, List<Patient>>(
  FamilyListController.new,
  retry: noAutomaticRetry,
);

/// Loads the linked family members and finishes onboarding.
final class FamilyListController extends AsyncNotifier<List<Patient>> {
  @override
  Future<List<Patient>> build() async {
    final saved = (await ref.read(userProfileRepositoryProvider).fetchUserProfile()).getOrThrow();
    return saved?.patients ?? const [];
  }

  /// "Book a caretaker": onboarding is complete (a profile with at least
  /// one family member), so the person continues at Home.
  void finishOnboarding() => ref.read(familyOnboardingRecorderProvider).reached(OnboardingDestination.userHome);
}

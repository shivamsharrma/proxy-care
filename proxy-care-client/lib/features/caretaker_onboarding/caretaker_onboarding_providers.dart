import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/core/di/error_providers.dart';
import 'package:proxy_care_client/core/di/network_providers.dart';
import 'package:proxy_care_client/core/router/route_guard_contribution.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/datasources/caretaker_api.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/datasources/ifsc_api.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/repositories/caretaker_onboarding_repository_impl.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/repositories/caretaker_photo_uploader_impl.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/repositories/payout_repository_impl.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_onboarding_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_photo_uploader.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/payout_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/book_identity_check.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/save_basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/submit_payout_account.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/kyc_step_guard.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// `/caretakers/me…`.
final caretakerApiProvider = Provider<CaretakerApi>(
  (ref) => CaretakerApi(
    ref.watch(dioProvider),
    errorLogger: ref.watch(parseErrorLoggerProvider),
  ),
);

final ifscApiProvider = Provider<IfscApi>(
  (ref) => IfscApi(
    ref.watch(dioProvider),
    errorLogger: ref.watch(parseErrorLoggerProvider),
  ),
);

/// The caretaker's KYC onboarding.
final caretakerOnboardingRepositoryProvider = Provider<CaretakerOnboardingRepository>(
  (ref) => CaretakerOnboardingRepositoryImpl(
    ref.watch(caretakerApiProvider),
    errorReporter: ref.watch(errorReporterProvider),
  ),
);

/// The payout account and IFSC lookups.
final payoutRepositoryProvider = Provider<PayoutRepository>(
  (ref) => PayoutRepositoryImpl(
    ref.watch(caretakerApiProvider),
    ref.watch(ifscApiProvider),
    errorReporter: ref.watch(errorReporterProvider),
  ),
);

/// Uploads the profile photo into the signed-in person's own folder.
final caretakerPhotoUploaderProvider = Provider<CaretakerPhotoUploader>(
  (ref) => CaretakerPhotoUploaderImpl(
    ref.watch(objectStorageProvider),
    userId: switch (ref.watch(authenticationStateProvider)) {
      Authenticated(:final user) => user.id,
      _ => null,
    },
    newId: const Uuid().v4,
  ),
);

/// The Caretaker app's onboarding progress, used by the shared session
/// start.
final caretakerOnboardingProgressProvider = Provider<RoleOnboardingProgress>(
  (ref) => CaretakerOnboardingProgress(ref.watch(caretakerOnboardingRepositoryProvider)),
);

/// C4 Book call.
final bookIdentityCheckProvider = Provider<BookIdentityCheck>(
  (ref) => BookIdentityCheck(
    caretakerOnboardingRepository: ref.watch(caretakerOnboardingRepositoryProvider),
    caretakerPhotoUploader: ref.watch(caretakerPhotoUploaderProvider),
  ),
);

/// C5 Submit for review.
final submitPayoutAccountProvider = Provider<SubmitPayoutAccount>(
  (ref) => SubmitPayoutAccount(
    payoutRepository: ref.watch(payoutRepositoryProvider),
    onboardingDestinationRecorder: ref.watch(caretakerOnboardingRecorderProvider),
  ),
);

/// C2 Save and continue.
final saveBasicInformationProvider = Provider<SaveBasicInformation>(
  (ref) => SaveBasicInformation(ref.watch(caretakerOnboardingRepositoryProvider)),
);

/// Moves the person on in the shared onboarding after a step is saved. No
/// default: the Caretaker app wires in the onboarding feature's recorder
/// (`onboardingOverridesFor` in `lib/app_routes.dart`).
final caretakerOnboardingRecorderProvider = Provider<OnboardingDestinationRecorder>(
  (ref) => throw UnimplementedError('caretakerOnboardingRecorderProvider is overridden per app.'),
);

/// The KYC step guard for the router, re-run whenever the known progress
/// changes. Combined with the onboarding guard in `lib/app_routes.dart`.
final kycStepGuardContributionProvider = Provider<RouteGuardContribution>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(kycProgressProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  return RouteGuardContribution(
    guards: [KycStepGuard(progress: () => ref.read(kycProgressProvider))],
    refresh: refresh,
  );
});

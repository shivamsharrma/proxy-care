import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/failure_banner.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/photo_identity_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/call_time_section.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/photo_section.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/photo_upload_progress.dart';

/// C4 Photo & identity check (Caretaker app): a camera-only profile photo
/// in the 96×120 portrait frame (taken, retaken and confirmed on the live
/// camera screen; replaced with Retake photo)
/// and the video KYC call time. Book call uploads the photo, books the
/// call and opens Payout account. Back returns to the checklist.
class PhotoIdentityScreen extends ConsumerWidget {
  const PhotoIdentityScreen({super.key});

  /// C4 is step 3 of the 4 MVP steps.
  static final _stepNumber = KycStep.PHOTO_AND_VIDEO_KYC.index + 1;
  static final _totalSteps = KycStep.PAYOUT_ACCOUNT.index + 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photoIdentityState = ref.watch(photoIdentityProvider);
    final stepProgressCaption = l10n.caretakerStepProgress(_stepNumber, _totalSteps);
    return OnboardingScaffold(
      title: l10n.caretakerPhotoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PcStepProgress(current: _stepNumber, total: _totalSteps, caption: stepProgressCaption, semanticLabel: stepProgressCaption),
          const SizedBox(height: PcSpacing.space6),
          const PhotoSection(),
          const SizedBox(height: PcSpacing.space8),
          const CallTimeSection(),
          if (photoIdentityState.isBooking) ...[
            const SizedBox(height: PcSpacing.space6),
            const PhotoUploadProgress(),
          ],
          if (_failureMessage(l10n, photoIdentityState.bookFailure) case final failureMessage?) ...[
            const SizedBox(height: PcSpacing.space4),
            FailureBanner(message: failureMessage),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'photoIdentity.book',
          child: PcButton(
            label: l10n.caretakerPhotoBook,
            fullWidth: true,
            loading: photoIdentityState.isBooking,
            disabledReason: _missingRequirementMessage(l10n, photoIdentityState),
            onPressed: photoIdentityState.canBook ? () => _book(context, ref) : null,
          ),
        ),
      ],
    );
  }

  Future<void> _book(BuildContext context, WidgetRef ref) async {
    final onboardingProgress = await ref.read(photoIdentityProvider.notifier).book();
    if (!context.mounted || onboardingProgress == null) return;
    context.go(CaretakerOnboardingRoutes.locationAfterSave(onboardingProgress));
  }

  /// What the disabled Book call is waiting for.
  static String? _missingRequirementMessage(AppLocalizations l10n, PhotoIdentityState photoIdentityState) {
    final hasPhoto = photoIdentityState.photo != null;
    final hasCallTime = photoIdentityState.callAt != null;
    if (!hasPhoto && !hasCallTime) return l10n.caretakerPhotoMissingBoth;
    if (!hasPhoto) return l10n.caretakerPhotoMissingPhoto;
    if (!hasCallTime) return l10n.caretakerPhotoMissingTime;
    return null;
  }

  static String? _failureMessage(AppLocalizations l10n, AppFailure? bookFailure) => switch (bookFailure) {
    null => null,
    PhotoUploadFailed() => l10n.caretakerPhotoUploadFailed,
    _ => l10n.caretakerSaveFailure(bookFailure),
  };
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/shared/widgets/async_value_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_checklist_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/kyc_step_list.dart';

/// C1 KYC checklist (Caretaker app): the four MVP steps with Done, Current
/// or To do, "Step n of 4" and Continue. Done and current steps open;
/// steps still to do are locked. A submitted application goes to Under
/// review instead. Back leaves the app.
class KycChecklistScreen extends ConsumerWidget {
  const KycChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(kycChecklistProvider, (_, nextChecklistProgress) {
      if (nextChecklistProgress case AsyncData(value: final onboardingProgress)) _leaveWhenSubmitted(context, onboardingProgress);
    });
    final l10n = AppLocalizations.of(context);
    final checklistProgress = ref.watch(kycChecklistProvider);
    final currentStep = checklistProgress.value?.currentStep;
    final currentStepLocation = currentStep == null ? null : CaretakerOnboardingRoutes.locationOfStep(currentStep);
    return OnboardingScaffold(
      title: l10n.caretakerChecklistTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeading(heading: l10n.caretakerChecklistHeading, description: l10n.caretakerChecklistBody),
          const SizedBox(height: PcSpacing.space6),
          AsyncValueBody(
            asyncValue: checklistProgress,
            data: (onboardingProgress) => KycStepList(onboardingProgress: onboardingProgress),
            loading: const KycStepListSkeleton(),
            failedMessage: l10n.caretakerChecklistLoadError,
            retryLabel: l10n.caretakerRetry,
            onRetry: () => ref.invalidate(kycChecklistProvider),
          ),
        ],
      ),
      actions: [
        Semantics(
          identifier: 'kycChecklist.continue',
          child: PcButton(
            label: l10n.caretakerChecklistContinue,
            fullWidth: true,
            onPressed: currentStepLocation == null ? null : () => context.go(currentStepLocation),
          ),
        ),
      ],
    );
  }

  /// A submitted (or approved) caretaker does not stay on the checklist.
  static void _leaveWhenSubmitted(BuildContext context, OnboardingProgress onboardingProgress) {
    final destinationLocation = switch (CaretakerOnboardingProgress.toOnboardingDestination(onboardingProgress)) {
      OnboardingDestination.underReview => CaretakerOnboardingRoutes.underReview.location(),
      OnboardingDestination.caretakerHome => CaretakerOnboardingRoutes.home.location(),
      _ => null,
    };
    if (destinationLocation != null) context.go(destinationLocation);
  }
}

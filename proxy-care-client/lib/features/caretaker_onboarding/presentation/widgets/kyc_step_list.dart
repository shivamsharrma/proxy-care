import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_sizes.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_value_labels.dart';

/// "Step n of 4" and the four steps as rows, each Done, Current or To do.
class KycStepList extends StatelessWidget {
  const KycStepList({super.key, required this.onboardingProgress});

  final OnboardingProgress onboardingProgress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stepProgressCaption = l10n.caretakerStepProgress(onboardingProgress.stepNumber, onboardingProgress.totalSteps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PcSpacing.space6,
      children: [
        PcStepProgress(
          current: onboardingProgress.stepNumber.clamp(0, onboardingProgress.totalSteps),
          total: onboardingProgress.totalSteps,
          caption: stepProgressCaption,
          semanticLabel: stepProgressCaption,
        ),
        PcListGroup(
          children: [
            for (final kycStepProgress in onboardingProgress.steps)
              Semantics(
                identifier: 'kycChecklist.step.${kycStepProgress.step.name}',
                child: PcChecklistRow(
                  title: l10n.kycStepLabel(kycStepProgress.step),
                  state: _rowState(kycStepProgress.state),
                  statusLabel: l10n.kycStepStateLabel(kycStepProgress.state),
                  onTap: _openStepCallback(context, kycStepProgress),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Done and current steps with a screen open it; locked steps and the
  /// mobile number (done at sign-in) do not.
  static VoidCallback? _openStepCallback(BuildContext context, KycStepProgress kycStepProgress) {
    final stepLocation = CaretakerOnboardingRoutes.locationOfStep(kycStepProgress.step);
    if (stepLocation == null || kycStepProgress.state == KycStepState.TODO) return null;
    return () => context.go(stepLocation);
  }

  static PcChecklistState _rowState(KycStepState kycStepState) => switch (kycStepState) {
    KycStepState.DONE => PcChecklistState.done,
    KycStepState.CURRENT => PcChecklistState.current,
    KycStepState.TODO => PcChecklistState.todo,
  };
}

/// Four row-shaped placeholders, announced once to screen readers.
class KycStepListSkeleton extends StatelessWidget {
  const KycStepListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).a11yCaretakerChecklistLoading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PcSkeleton.line(widthFactor: 0.3),
          const SizedBox(height: PcSpacing.space6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PcSpacing.space3,
            children: [for (var skeletonRowIndex = 0; skeletonRowIndex < 4; skeletonRowIndex++) const PcSkeleton(height: PcSizes.checklistRow)],
          ),
        ],
      ),
    );
  }
}

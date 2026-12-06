import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_sizes.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_checklist_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_value_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';

/// C1 KYC checklist (Caretaker app): the four MVP steps with Done, Current
/// or To do, "Step n of 4" and Continue. Done and current steps open;
/// steps still to do are locked. A submitted application goes to Under
/// review instead. Back leaves the app.
class KycChecklistScreen extends ConsumerWidget {
  const KycChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(kycChecklistProvider, (_, next) {
      if (next case AsyncData(:final value)) _leaveWhenSubmitted(context, value);
    });
    final l10n = AppLocalizations.of(context);
    final checklist = ref.watch(kycChecklistProvider);
    final current = checklist.value?.currentStep;
    final currentLocation = current == null ? null : CaretakerOnboardingRoutes.locationOfStep(current);
    return OnboardingScaffold(
      title: l10n.caretakerChecklistTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.caretakerChecklistHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space2),
          Text(l10n.caretakerChecklistBody, style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.textMuted)),
          const SizedBox(height: PcSpacing.space6),
          _content(l10n, ref, checklist),
        ],
      ),
      actions: [
        Semantics(
          identifier: 'kycChecklist.continue',
          child: PcButton(
            label: l10n.caretakerChecklistContinue,
            fullWidth: true,
            onPressed: currentLocation == null ? null : () => context.go(currentLocation),
          ),
        ),
      ],
    );
  }

  Widget _content(AppLocalizations l10n, WidgetRef ref, AsyncValue<OnboardingProgress> checklist) {
    if (checklist.hasValue) return _Steps(progress: checklist.requireValue);
    if (!checklist.isLoading && checklist.hasError) {
      return LoadFailed(
        message: l10n.caretakerChecklistLoadError,
        retryLabel: l10n.caretakerRetry,
        onRetry: () => ref.invalidate(kycChecklistProvider),
      );
    }
    return const _LoadingSteps();
  }

  /// A submitted (or approved) caretaker does not stay on the checklist.
  static void _leaveWhenSubmitted(BuildContext context, OnboardingProgress progress) {
    final location = switch (CaretakerOnboardingProgress.toOnboardingDestination(progress)) {
      OnboardingDestination.underReview => CaretakerOnboardingRoutes.underReview.location(),
      OnboardingDestination.caretakerHome => CaretakerOnboardingRoutes.home.location(),
      _ => null,
    };
    if (location != null) context.go(location);
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.progress});

  final OnboardingProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = l10n.caretakerStepProgress(progress.stepNumber, progress.totalSteps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PcStepProgress(
          current: progress.stepNumber.clamp(0, progress.totalSteps),
          total: progress.totalSteps,
          caption: caption,
          semanticLabel: caption,
        ),
        const SizedBox(height: PcSpacing.space6),
        PcListGroup(
          children: [
            for (final entry in progress.steps)
              Semantics(
                identifier: 'kycChecklist.step.${entry.step.name}',
                child: PcChecklistRow(
                  title: l10n.kycStepLabel(entry.step),
                  state: _rowState(entry.state),
                  statusLabel: l10n.kycStepStateLabel(entry.state),
                  onTap: _opener(context, entry),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Done and current steps with a screen open it; locked steps and the
  /// mobile number (done at sign-in) do not.
  static VoidCallback? _opener(BuildContext context, KycStepProgress entry) {
    final location = CaretakerOnboardingRoutes.locationOfStep(entry.step);
    if (location == null || entry.state == KycStepState.TODO) return null;
    return () => context.go(location);
  }

  static PcChecklistState _rowState(KycStepState state) => switch (state) {
    KycStepState.DONE => PcChecklistState.done,
    KycStepState.CURRENT => PcChecklistState.current,
    KycStepState.TODO => PcChecklistState.todo,
  };
}

/// Four row-shaped placeholders, announced once to screen readers.
class _LoadingSteps extends StatelessWidget {
  const _LoadingSteps();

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
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(height: PcSpacing.space3),
            const PcSkeleton(height: PcSizes.checklistRow),
          ],
        ],
      ),
    );
  }
}

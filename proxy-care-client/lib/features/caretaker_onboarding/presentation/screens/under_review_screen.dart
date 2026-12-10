import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/shared/widgets/async_value_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/under_review_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/under_review_content.dart';

/// C6 Under review (Caretaker app): the status timeline (details
/// submitted, bank account, video KYC call, approval), Reschedule call,
/// Update bank details after a failed bank check, and Go to home. A
/// rejected application shows the reason, with no reschedule and no Home.
/// Refreshes on open, on return to the app and on pull-to-refresh. Back
/// leaves the app.
class UnderReviewScreen extends ConsumerWidget {
  const UnderReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(underReviewProvider, (_, nextUnderReviewState) {
      if (nextUnderReviewState case AsyncData(value: final underReviewState)) _leaveWhenMovedOn(context, underReviewState.progress);
    });
    final l10n = AppLocalizations.of(context);
    final underReviewAsync = ref.watch(underReviewProvider);
    final onboardingProgress = underReviewAsync.value?.progress;
    return OnboardingScaffold(
      title: l10n.caretakerReviewTitle,
      onRefresh: ref.read(underReviewProvider.notifier).refresh,
      body: AsyncValueBody(
        asyncValue: underReviewAsync,
        data: (underReviewState) => UnderReviewContent(underReviewState: underReviewState),
        loading: const Center(child: CircularProgressIndicator()),
        failedMessage: l10n.caretakerReviewLoadError,
        retryLabel: l10n.caretakerRetry,
        onRetry: () => ref.invalidate(underReviewProvider),
      ),
      actions: [
        if (onboardingProgress != null && !onboardingProgress.isRejected)
          Semantics(
            identifier: 'underReview.goHome',
            child: PcButton(
              label: l10n.caretakerReviewGoHome,
              variant: PcButtonVariant.outlined,
              fullWidth: true,
              onPressed: () => context.go(CaretakerOnboardingRoutes.home.location()),
            ),
          ),
      ],
    );
  }

  /// An approved caretaker goes to Home; one whose application is not
  /// submitted goes to the checklist.
  static void _leaveWhenMovedOn(BuildContext context, OnboardingProgress onboardingProgress) {
    final destinationLocation = switch (CaretakerOnboardingProgress.toOnboardingDestination(onboardingProgress)) {
      OnboardingDestination.caretakerHome => CaretakerOnboardingRoutes.home.location(),
      OnboardingDestination.kycChecklist => CaretakerOnboardingRoutes.checklist.location(),
      _ => null,
    };
    if (destinationLocation != null) context.go(destinationLocation);
  }
}

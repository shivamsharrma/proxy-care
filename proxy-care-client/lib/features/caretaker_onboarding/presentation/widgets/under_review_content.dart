import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/under_review_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/review_timeline.dart';
import 'package:proxy_care_client/shared/widgets/failure_banner.dart';

/// What Under review shows once loaded: the heading, a rejection reason
/// or the waiting note, the timeline and a failed reschedule's error.
class UnderReviewContent extends StatelessWidget {
  const UnderReviewContent({super.key, required this.underReviewState});

  final UnderReviewState underReviewState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pcColors = context.pc.colors;
    final onboardingProgress = underReviewState.progress;
    final rescheduleFailure = underReviewState.rescheduleFailure;
    final failureMessage = rescheduleFailure == null ? null : l10n.caretakerSaveFailure(rescheduleFailure);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            onboardingProgress.isRejected ? l10n.caretakerReviewRejectedHeading : l10n.caretakerReviewHeading,
            style: PcTypeScale.h2.copyWith(color: pcColors.text),
          ),
        ),
        const SizedBox(height: PcSpacing.space2),
        if (onboardingProgress.isRejected)
          PcBanner.note(message: _rejectionMessage(l10n, onboardingProgress.rejectedReason), tone: PcTone.error, icon: const Icon(Icons.error_outline))
        else
          Text(l10n.caretakerReviewBody, style: PcTypeScale.bodyLg.copyWith(color: pcColors.textMuted)),
        const SizedBox(height: PcSpacing.space6),
        ReviewTimeline(underReviewState: underReviewState),
        if (failureMessage != null) ...[
          const SizedBox(height: PcSpacing.space4),
          FailureBanner(message: failureMessage),
        ],
      ],
    );
  }

  static String _rejectionMessage(AppLocalizations l10n, String? rejectedReason) => rejectedReason == null ? l10n.caretakerReviewRejectedHeading : l10n.caretakerReviewRejectedReason(rejectedReason);
}

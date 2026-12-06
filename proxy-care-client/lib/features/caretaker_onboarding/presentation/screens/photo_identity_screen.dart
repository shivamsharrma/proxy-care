import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/photo_identity_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_call_time_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/vkyc_time_picker_sheet.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';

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
    final state = ref.watch(photoIdentityProvider);
    final controller = ref.read(photoIdentityProvider.notifier);
    final caption = l10n.caretakerStepProgress(_stepNumber, _totalSteps);
    return OnboardingScaffold(
      title: l10n.caretakerPhotoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PcStepProgress(current: _stepNumber, total: _totalSteps, caption: caption, semanticLabel: caption),
          const SizedBox(height: PcSpacing.space6),
          _PhotoSection(state: state, controller: controller),
          const SizedBox(height: PcSpacing.space8),
          _CallTimeSection(state: state, controller: controller),
          if (state.isBooking) ...[
            const SizedBox(height: PcSpacing.space6),
            const _UploadProgress(),
          ],
          if (_failureMessage(l10n, state.bookFailure) case final message?) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(message: message, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'photoIdentity.book',
          child: PcButton(
            label: l10n.caretakerPhotoBook,
            fullWidth: true,
            loading: state.isBooking,
            disabledReason: _missing(l10n, state),
            onPressed: state.canBook ? () => _book(context, ref) : null,
          ),
        ),
      ],
    );
  }

  Future<void> _book(BuildContext context, WidgetRef ref) async {
    final progress = await ref.read(photoIdentityProvider.notifier).book();
    if (!context.mounted || progress == null) return;
    context.go(CaretakerOnboardingRoutes.locationAfterSave(progress));
  }

  /// What the disabled Book call is waiting for.
  static String? _missing(AppLocalizations l10n, PhotoIdentityState state) {
    final hasPhoto = state.photo != null;
    final hasTime = state.callAt != null;
    if (!hasPhoto && !hasTime) return l10n.caretakerPhotoMissingBoth;
    if (!hasPhoto) return l10n.caretakerPhotoMissingPhoto;
    if (!hasTime) return l10n.caretakerPhotoMissingTime;
    return null;
  }

  static String? _failureMessage(AppLocalizations l10n, AppFailure? failure) => switch (failure) {
    null => null,
    PhotoUploadFailed() => l10n.caretakerPhotoUploadFailed,
    _ => l10n.caretakerSaveFailure(failure),
  };
}

/// The portrait frame, the guidance and the camera actions.
class _PhotoSection extends ConsumerWidget {
  const _PhotoSection({required this.state, required this.controller});

  final PhotoIdentityState state;
  final PhotoIdentityController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canOpenSettings = ref.watch(cameraPermissionProvider).canOpenSettings;
    final colors = context.pc.colors;
    final shown = state.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.caretakerPhotoHeading, style: PcTypeScale.h2.copyWith(color: colors.text)),
        const SizedBox(height: PcSpacing.space2),
        Text(l10n.caretakerPhotoGuidance, style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted)),
        const SizedBox(height: PcSpacing.space4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PcPortraitPhotoFrame(
              photo: shown == null ? null : MemoryImage(shown.bytes),
              semanticLabel: shown == null ? l10n.a11yCaretakerPhotoEmpty : l10n.a11yCaretakerPhotoTaken,
            ),
            const SizedBox(width: PcSpacing.space4),
            Expanded(
              child: _PhotoActions(state: state, controller: controller),
            ),
          ],
        ),
        if (state.cameraProblem case final problem?) ...[
          const SizedBox(height: PcSpacing.space4),
          _CameraProblemNote(problem: problem, onOpenSettings: canOpenSettings ? controller.openSettings : null),
        ],
      ],
    );
  }
}

class _PhotoActions extends StatelessWidget {
  const _PhotoActions({required this.state, required this.controller});

  final PhotoIdentityState state;
  final PhotoIdentityController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled = !state.isBooking;
    Widget button(String id, String label, PcButtonVariant variant, Future<void> Function() onPressed) => Semantics(
      identifier: id,
      child: PcButton(label: label, variant: variant, fullWidth: true, onPressed: enabled ? onPressed : null),
    );
    final hasPhoto = state.photo != null;
    return button(
      hasPhoto ? 'photoIdentity.replacePhoto' : 'photoIdentity.takePhoto',
      hasPhoto ? l10n.caretakerPhotoReplace : l10n.caretakerPhotoTake,
      PcButtonVariant.outlined,
      controller.takePhoto,
    );
  }
}

/// Why the camera did not open; for a refused permission, Open settings
/// where the device has settings to open (not in a browser).
class _CameraProblemNote extends StatelessWidget {
  const _CameraProblemNote({required this.problem, required this.onOpenSettings});

  final CameraProblem problem;

  /// Null where there are no settings to open (a browser).
  final Future<void> Function()? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (problem == CameraProblem.unavailable) {
      return PcBanner.note(message: l10n.caretakerPhotoCameraUnavailable, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true);
    }
    final denied = PcBanner.note(message: l10n.caretakerPhotoPermissionDenied, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true);
    final openSettings = onOpenSettings;
    if (openSettings == null) return denied;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        denied,
        const SizedBox(height: PcSpacing.space2),
        Semantics(
          identifier: 'photoIdentity.openSettings',
          child: PcButton(label: l10n.caretakerPhotoOpenSettings, variant: PcButtonVariant.text, onPressed: openSettings),
        ),
      ],
    );
  }
}

/// The video KYC call time, the picker and its inline error.
class _CallTimeSection extends ConsumerWidget {
  const _CallTimeSection({required this.state, required this.controller});

  final PhotoIdentityState state;
  final PhotoIdentityController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pc = context.pc;
    final callAt = state.callAt;
    final value = callAt == null ? l10n.caretakerCallChoose : l10n.callTimeLabel(callAt, now: ref.read(clockProvider)(), formatters: ref.watch(displayFormattersProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.caretakerCallHeading, style: PcTypeScale.h2.copyWith(color: pc.colors.text)),
        const SizedBox(height: PcSpacing.space2),
        Text(l10n.caretakerCallBody, style: PcTypeScale.bodyLg.copyWith(color: pc.colors.textMuted)),
        const SizedBox(height: PcSpacing.space4),
        Semantics(
          identifier: 'photoIdentity.callTime',
          child: PcListGroup(
            children: [
              PcListRow(
                title: value,
                meta: l10n.caretakerCallTimeLabel,
                leading: const PcIconWell(icon: Icon(Icons.event_outlined)),
                onTap: state.isBooking ? null : () => _pick(context),
              ),
            ],
          ),
        ),
        if (state.isCallTimeInPast) ...[
          const SizedBox(height: PcSpacing.space1),
          Semantics(
            liveRegion: true,
            child: Text(l10n.caretakerCallTimeInPast, style: pc.text.helper.copyWith(color: pc.colors.errorTone.accent)),
          ),
        ],
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final chosen = await showVkycTimePicker(context, initial: state.callAt);
    if (chosen != null) controller.chooseCallTime(chosen);
  }
}

/// The photo upload in progress. The storage SDK reports no progress, so
/// the bar is indeterminate (OQ-9).
class _UploadProgress extends StatelessWidget {
  const _UploadProgress();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      label: l10n.caretakerPhotoUploading,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: PcSpacing.space2),
            Text(l10n.caretakerPhotoUploading, style: PcTypeScale.bodyMd.copyWith(color: context.pc.colors.textMuted)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/platform_providers.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/pc_theme.dart';
import '../../../../core/theme/tokens/pc_colors.dart';
import '../../../../core/theme/tokens/pc_spacing.dart';
import '../../../../core/theme/tokens/pc_typography.dart';
import '../../../../shared/widgets/design_system.dart';
import '../../../onboarding/presentation/widgets/onboarding_scaffold.dart';
import '../../caretaker_onboarding_routes.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/failures/caretaker_onboarding_failures.dart';
import '../controllers/photo_identity_controller.dart';
import '../widgets/caretaker_labels.dart';
import '../widgets/vkyc_time_picker_sheet.dart';

/// C4 Photo & identity check (Caretaker app): a camera-only profile photo
/// in the 96×120 portrait frame (take, retake before confirming, replace)
/// and the video KYC call time. Book call uploads the photo, books the
/// call and opens Payout account. Back returns to the checklist.
class PhotoIdentityScreen extends ConsumerWidget {
  /// Creates the screen.
  const PhotoIdentityScreen({super.key});

  /// C4 is step 3 of the 4 MVP steps.
  static final _stepNumber = KycStep.photoAndVideoKyc.index + 1;
  static final _totalSteps = KycStep.payoutAccount.index + 1;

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
class _PhotoSection extends StatelessWidget {
  const _PhotoSection({required this.state, required this.controller});

  final PhotoIdentityState state;
  final PhotoIdentityController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    final shown = state.capture ?? state.photo;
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
          _CameraProblemNote(problem: problem, onOpenSettings: controller.openSettings),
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
    if (state.capture != null) {
      return Column(
        children: [
          button('photoIdentity.usePhoto', l10n.caretakerPhotoUse, PcButtonVariant.tonal, () async => controller.confirmPhoto()),
          const SizedBox(height: PcSpacing.space2),
          button('photoIdentity.retake', l10n.caretakerPhotoRetake, PcButtonVariant.text, controller.takePhoto),
        ],
      );
    }
    final hasPhoto = state.photo != null;
    return button(
      hasPhoto ? 'photoIdentity.replacePhoto' : 'photoIdentity.takePhoto',
      hasPhoto ? l10n.caretakerPhotoReplace : l10n.caretakerPhotoTake,
      PcButtonVariant.outlined,
      controller.takePhoto,
    );
  }
}

/// Why the camera did not open; for a refused permission, Open settings.
class _CameraProblemNote extends StatelessWidget {
  const _CameraProblemNote({required this.problem, required this.onOpenSettings});

  final CameraProblem problem;
  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (problem == CameraProblem.unavailable) {
      return PcBanner.note(message: l10n.caretakerPhotoCameraUnavailable, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PcBanner.note(message: l10n.caretakerPhotoPermissionDenied, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true),
        const SizedBox(height: PcSpacing.space2),
        Semantics(
          identifier: 'photoIdentity.openSettings',
          child: PcButton(label: l10n.caretakerPhotoOpenSettings, variant: PcButtonVariant.text, onPressed: onOpenSettings),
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

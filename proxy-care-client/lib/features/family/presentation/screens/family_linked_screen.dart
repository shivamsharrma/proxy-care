import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_list_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/patient_card.dart';

/// 06 Family linked (User app): every linked family member in the order
/// added, with edit; Add another; and Book a caretaker, which finishes
/// onboarding and opens Home. Back leaves the app.
class FamilyLinkedScreen extends ConsumerWidget {
  /// Creates the screen.
  const FamilyLinkedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final family = ref.watch(familyListProvider);
    return OnboardingScaffold(
      title: l10n.familyLinkedTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.familyLinkedHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          _familyList(l10n, ref, family),
          const SizedBox(height: PcSpacing.space6),
          PcBanner.note(message: l10n.familyLinkedPayNote, icon: const Icon(Icons.info_outline)),
        ],
      ),
      actions: [
        Semantics(
          identifier: 'familyLinked.book',
          child: PcButton(
            label: l10n.familyLinkedBook,
            fullWidth: true,
            onPressed: family.hasValue ? () => _book(context, ref) : null,
          ),
        ),
        Semantics(
          identifier: 'familyLinked.addAnother',
          child: PcButton(
            label: l10n.familyLinkedAddAnother,
            variant: PcButtonVariant.outlined,
            fullWidth: true,
            onPressed: () => context.go(FamilyRoutes.addMember.location()),
          ),
        ),
      ],
    );
  }

  Widget _familyList(AppLocalizations l10n, WidgetRef ref, AsyncValue<List<Patient>> family) {
    if (family.hasValue) return _PatientCards(patients: family.requireValue);
    if (!family.isLoading && family.hasError) {
      return LoadFailed(
        message: l10n.familyLinkedLoadError,
        retryLabel: l10n.familyLinkedRetry,
        onRetry: () => ref.invalidate(familyListProvider),
      );
    }
    return const _LoadingCards();
  }

  void _book(BuildContext context, WidgetRef ref) {
    ref.read(familyListProvider.notifier).finishOnboarding();
    context.go(FamilyRoutes.home.location());
  }
}

class _PatientCards extends StatelessWidget {
  const _PatientCards({required this.patients});

  final List<Patient> patients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final patient in patients) ...[
          if (patient != patients.first) const SizedBox(height: PcSpacing.space3),
          PatientCard(patient: patient, onEdit: () => _edit(context, patient)),
        ],
      ],
    );
  }

  static void _edit(BuildContext context, Patient patient) {
    final id = patient.id;
    if (id != null) context.go(FamilyRoutes.editMemberLocation(id));
  }
}

/// Two card-shaped placeholders, announced once to screen readers.
class _LoadingCards extends StatelessWidget {
  const _LoadingCards();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).a11yFamilyLoading,
      liveRegion: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientCardSkeleton(),
          SizedBox(height: PcSpacing.space3),
          PatientCardSkeleton(),
        ],
      ),
    );
  }
}

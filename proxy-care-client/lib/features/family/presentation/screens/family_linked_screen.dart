import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/async_value_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';
import 'package:proxy_care_client/features/family/routes/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_list_controller.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/patient_card_list.dart';

/// 06 Family linked (User app): every linked family member in the order
/// added, with edit; Add another; and Book a caretaker, which finishes
/// onboarding and opens Home. Back leaves the app.
class FamilyLinkedScreen extends ConsumerWidget {
  const FamilyLinkedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final familyPatients = ref.watch(familyListProvider);
    return OnboardingScaffold(
      title: l10n.familyLinkedTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PcSpacing.space6,
        children: [
          ScreenHeading(heading: l10n.familyLinkedHeading),
          AsyncValueBody(
            asyncValue: familyPatients,
            data: (patients) => PatientCardList(patients: patients),
            loading: const PatientCardListSkeleton(),
            failedMessage: l10n.familyLinkedLoadError,
            retryLabel: l10n.familyLinkedRetry,
            onRetry: () => ref.invalidate(familyListProvider),
          ),
          PcBanner.note(message: l10n.familyLinkedPayNote, icon: const Icon(Icons.info_outline)),
        ],
      ),
      actions: [
        Semantics(
          identifier: 'familyLinked.book',
          child: PcButton(
            label: l10n.familyLinkedBook,
            fullWidth: true,
            onPressed: familyPatients.hasValue ? () => _book(context, ref) : null,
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

  void _book(BuildContext context, WidgetRef ref) {
    ref.read(familyListProvider.notifier).finishOnboarding();
    context.go(FamilyRoutes.home.location());
  }
}

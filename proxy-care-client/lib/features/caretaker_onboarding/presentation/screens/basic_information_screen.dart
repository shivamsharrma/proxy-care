import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/basic_information_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/basic_information_fields.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_value_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// C2 Basic information (Caretaker app): name as on Aadhaar, sex, age,
/// email, the read-only contact number, residential address, and the
/// optional occupation and marital status. Save and continue saves and
/// opens the current step (Photo & identity check after a first save).
/// Back discards unsaved changes, with no dialog, and returns to the
/// checklist.
class BasicInformationScreen extends ConsumerWidget {
  const BasicInformationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    OnboardingScaffold scaffoldOf(Widget body) => OnboardingScaffold(
      title: l10n.caretakerBasicInfoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: body,
    );
    return ref
        .watch(basicInformationFormProvider)
        .when(
          data: (_) => const _BasicInformationForm(),
          loading: () => scaffoldOf(const Center(child: CircularProgressIndicator())),
          error: (_, _) => scaffoldOf(
            LoadFailed(
              message: l10n.caretakerBasicInfoLoadError,
              retryLabel: l10n.caretakerRetry,
              onRetry: () => ref.invalidate(basicInformationFormProvider),
            ),
          ),
        );
  }
}

class _BasicInformationForm extends ConsumerStatefulWidget {
  const _BasicInformationForm();

  @override
  ConsumerState<_BasicInformationForm> createState() => _BasicInformationFormState();
}

class _BasicInformationFormState extends ConsumerState<_BasicInformationForm> {
  late final BasicInformationFormState _initialFormState = ref.read(basicInformationFormProvider).requireValue;
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.draft.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.draft.age);
  late final TextEditingController _emailController = TextEditingController(text: _initialFormState.draft.email);
  late final TextEditingController _contactNumberController = TextEditingController(text: _initialFormState.contactNumber?.display ?? '');
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.draft.address);
  late final TextEditingController _occupationController = TextEditingController(text: _initialFormState.draft.occupation);

  @override
  void dispose() {
    for (final textEditingController in [_fullNameController, _ageController, _emailController, _contactNumberController, _addressController, _occupationController]) {
      textEditingController.dispose();
    }
    super.dispose();
  }

  Future<void> _saveBasicInformation() async {
    final onboardingProgress = await ref.read(basicInformationFormProvider.notifier).save();
    if (!mounted || onboardingProgress == null) return;
    context.go(CaretakerOnboardingRoutes.locationAfterSave(onboardingProgress));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(basicInformationFormProvider).requireValue;
    final basicInformationFormController = ref.read(basicInformationFormProvider.notifier);
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.caretakerSaveFailure(saveFailure);
    return OnboardingScaffold(
      title: l10n.caretakerBasicInfoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.caretakerBasicInfoHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          BasicInformationFullNameField(textEditingController: _fullNameController),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.caretakerBasicInfoSexLabel,
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.draft.sex,
              labelOf: l10n.caretakerSexLabel,
              onTap: basicInformationFormController.chooseSex,
              idPrefix: 'basicInformation.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          BasicInformationAgeField(textEditingController: _ageController),
          const SizedBox(height: PcSpacing.space4),
          BasicInformationEmailField(textEditingController: _emailController),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'basicInformation.contactNumber',
            child: PcTextField(label: l10n.caretakerBasicInfoContactLabel, controller: _contactNumberController, readOnly: true),
          ),
          const SizedBox(height: PcSpacing.space4),
          BasicInformationAddressField(textEditingController: _addressController),
          const SizedBox(height: PcSpacing.space4),
          BasicInformationOccupationField(textEditingController: _occupationController),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.caretakerBasicInfoMaritalLabel,
            child: ChoiceChips<MaritalStatus>(
              options: MaritalStatus.values,
              selected: form.draft.maritalStatus,
              labelOf: l10n.maritalStatusLabel,
              onTap: basicInformationFormController.toggleMaritalStatus,
              idPrefix: 'basicInformation.maritalStatus',
            ),
          ),
          if (failureMessage != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(message: failureMessage, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'basicInformation.save',
          child: PcButton(
            label: l10n.caretakerBasicInfoSave,
            fullWidth: true,
            loading: form.isSaving,
            disabledReason: form.requiredFieldsLeft > 0 ? l10n.caretakerBasicInfoFieldsLeft(form.requiredFieldsLeft) : null,
            onPressed: form.canSave ? _saveBasicInformation : null,
          ),
        ),
      ],
    );
  }
}

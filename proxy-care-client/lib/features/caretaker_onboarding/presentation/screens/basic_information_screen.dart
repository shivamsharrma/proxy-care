import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/basic_information_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/basic_information_fields.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_form_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_load_scaffold.dart';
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
    void backToChecklist() => context.go(CaretakerOnboardingRoutes.checklist.location());
    return ref
        .watch(basicInformationFormProvider)
        .when(
          data: (_) => const _BasicInformationForm(),
          loading: () => OnboardingLoadScaffold.loading(title: l10n.caretakerBasicInfoTitle, onBack: backToChecklist),
          error: (_, _) => OnboardingLoadScaffold.failed(
            title: l10n.caretakerBasicInfoTitle,
            onBack: backToChecklist,
            message: l10n.caretakerBasicInfoLoadError,
            retryLabel: l10n.caretakerRetry,
            onRetry: () => ref.invalidate(basicInformationFormProvider),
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
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.age);
  late final TextEditingController _emailController = TextEditingController(text: _initialFormState.email);
  late final TextEditingController _contactNumberController = TextEditingController(text: _initialFormState.contactNumber?.display ?? '');
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.address);
  late final TextEditingController _occupationController = TextEditingController(text: _initialFormState.occupation);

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
    final basicInformationFormState = ref.watch(basicInformationFormProvider).requireValue;
    final saveFailure = basicInformationFormState.saveFailure;
    return OnboardingScaffold(
      title: l10n.caretakerBasicInfoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: OnboardingFormBody(
        heading: l10n.caretakerBasicInfoHeading,
        fields: [
          BasicInformationFullNameField(textEditingController: _fullNameController),
          const BasicInformationSexField(),
          BasicInformationAgeField(textEditingController: _ageController),
          BasicInformationEmailField(textEditingController: _emailController),
          BasicInformationContactNumberField(textEditingController: _contactNumberController),
          BasicInformationAddressField(textEditingController: _addressController),
          BasicInformationOccupationField(textEditingController: _occupationController),
          const BasicInformationMaritalStatusField(),
        ],
        failureMessage: saveFailure == null ? null : l10n.caretakerSaveFailure(saveFailure),
      ),
      actions: [
        Semantics(
          identifier: 'basicInformation.save',
          child: PcButton(
            label: l10n.caretakerBasicInfoSave,
            fullWidth: true,
            loading: basicInformationFormState.isSaving,
            disabledReason: basicInformationFormState.requiredFieldsLeft > 0 ? l10n.caretakerBasicInfoFieldsLeft(basicInformationFormState.requiredFieldsLeft) : null,
            onPressed: basicInformationFormState.canSave ? _saveBasicInformation : null,
          ),
        ),
      ],
    );
  }
}

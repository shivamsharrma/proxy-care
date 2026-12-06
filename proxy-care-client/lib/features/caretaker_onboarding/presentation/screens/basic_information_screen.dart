import 'package:flutter/services.dart';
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
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/leave_focus_listener.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/basic_information_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/caretaker_labels.dart';

/// C2 Basic information (Caretaker app): name as on Aadhaar, sex, age,
/// email, the read-only contact number, residential address, and the
/// optional occupation and marital status. Save and continue saves and
/// opens the current step (Photo & identity check after a first save).
/// Back discards unsaved changes, with no dialog, and returns to the
/// checklist.
class BasicInformationScreen extends ConsumerWidget {
  /// Creates the screen.
  const BasicInformationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(basicInformationFormProvider);
    if (form.hasValue) return const _BasicInformationForm();
    final failed = !form.isLoading && form.hasError;
    return OnboardingScaffold(
      title: l10n.caretakerBasicInfoTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: failed
          ? LoadFailed(
              message: l10n.caretakerBasicInfoLoadError,
              retryLabel: l10n.caretakerRetry,
              onRetry: () => ref.invalidate(basicInformationFormProvider),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _BasicInformationForm extends ConsumerStatefulWidget {
  const _BasicInformationForm();

  @override
  ConsumerState<_BasicInformationForm> createState() => _BasicInformationFormState();
}

class _BasicInformationFormState extends ConsumerState<_BasicInformationForm> {
  late final BasicInformationFormState _initial = ref.read(basicInformationFormProvider).requireValue;
  late final TextEditingController _fullName = TextEditingController(text: _initial.fullName);
  late final TextEditingController _age = TextEditingController(text: _initial.age);
  late final TextEditingController _email = TextEditingController(text: _initial.email);
  late final TextEditingController _contact = TextEditingController(text: _initial.contactNumber?.display ?? '');
  late final TextEditingController _address = TextEditingController(text: _initial.address);
  late final TextEditingController _occupation = TextEditingController(text: _initial.occupation);

  @override
  void dispose() {
    for (final controller in [_fullName, _age, _email, _contact, _address, _occupation]) {
      controller.dispose();
    }
    super.dispose();
  }

  BasicInformationFormController get _controller => ref.read(basicInformationFormProvider.notifier);

  Future<void> _save() async {
    final progress = await _controller.save();
    if (!mounted || progress == null) return;
    context.go(CaretakerOnboardingRoutes.locationAfterSave(progress));
  }

  void _back() => context.go(CaretakerOnboardingRoutes.checklist.location());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(basicInformationFormProvider).requireValue;
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.caretakerSaveFailure(saveFailure);
    return OnboardingScaffold(
      title: l10n.caretakerBasicInfoTitle,
      onBack: _back,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.caretakerBasicInfoHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          _fullNameField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.caretakerBasicInfoSexLabel,
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.sex,
              labelOf: l10n.caretakerSexLabel,
              onTap: _controller.chooseSex,
              idPrefix: 'basicInformation.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          _ageField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _emailField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'basicInformation.contactNumber',
            child: PcTextField(label: l10n.caretakerBasicInfoContactLabel, controller: _contact, readOnly: true),
          ),
          const SizedBox(height: PcSpacing.space4),
          _addressField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'basicInformation.occupation',
            child: PcTextField(
              label: l10n.caretakerBasicInfoOccupationLabel,
              controller: _occupation,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.occupationMaxLength)],
              onChanged: _controller.editOccupation,
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.caretakerBasicInfoMaritalLabel,
            child: ChoiceChips<MaritalStatus>(
              options: MaritalStatus.values,
              selected: form.maritalStatus,
              labelOf: l10n.maritalStatusLabel,
              onTap: _controller.toggleMaritalStatus,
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
            onPressed: form.canSave ? _save : null,
          ),
        ),
      ],
    );
  }

  Widget _fullNameField(AppLocalizations l10n, BasicInformationFormState form) {
    final problem = form.fullNameError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(BasicInformationField.fullName),
      child: Semantics(
        identifier: 'basicInformation.fullName',
        child: PcTextField(
          label: l10n.caretakerBasicInfoNameLabel,
          isRequired: true,
          controller: _fullName,
          helper: l10n.caretakerBasicInfoNameHelper,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          error: problem == null
              ? null
              : l10n.caretakerNameProblem(
                  problem,
                  missing: l10n.caretakerBasicInfoNameMissing,
                  minLength: BasicInformationRules.nameMinLength,
                  maxLength: BasicInformationRules.nameMaxLength,
                ),
          onChanged: _controller.editFullName,
        ),
      ),
    );
  }

  Widget _ageField(AppLocalizations l10n, BasicInformationFormState form) {
    final problem = form.ageError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(BasicInformationField.age),
      child: Semantics(
        identifier: 'basicInformation.age',
        child: PcTextField(
          label: l10n.caretakerBasicInfoAgeLabel,
          isRequired: true,
          controller: _age,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: BasicInformationRules.ageMaxDigits),
          error: switch (problem) {
            null => null,
            CaretakerAgeProblem.missing => l10n.caretakerBasicInfoAgeMissing,
            CaretakerAgeProblem.underage => l10n.caretakerBasicInfoAgeUnderage,
            CaretakerAgeProblem.outOfRange => l10n.familyAgeOutOfRange(BasicInformationRules.minAge, BasicInformationRules.maxAge),
          },
          onChanged: _controller.editAge,
        ),
      ),
    );
  }

  Widget _emailField(AppLocalizations l10n, BasicInformationFormState form) {
    final problem = form.emailError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(BasicInformationField.email),
      child: Semantics(
        identifier: 'basicInformation.email',
        child: PcTextField(
          label: l10n.caretakerBasicInfoEmailLabel,
          isRequired: true,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.emailMaxLength)],
          error: switch (problem) {
            EmailProblem.missing => l10n.caretakerBasicInfoEmailMissing,
            EmailProblem.invalid => l10n.caretakerBasicInfoEmailInvalid,
            null => form.isEmailInUse ? l10n.caretakerBasicInfoEmailInUse : null,
          },
          onChanged: _controller.editEmail,
        ),
      ),
    );
  }

  Widget _addressField(AppLocalizations l10n, BasicInformationFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(BasicInformationField.address),
      child: Semantics(
        identifier: 'basicInformation.address',
        child: PcTextField(
          label: l10n.caretakerBasicInfoAddressLabel,
          isRequired: true,
          multiline: true,
          controller: _address,
          inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.addressMaxLength)],
          autofillHints: const [AutofillHints.fullStreetAddress],
          error: form.showsAddressMissing ? l10n.caretakerBasicInfoAddressMissing : null,
          onChanged: _controller.editAddress,
        ),
      ),
    );
  }
}

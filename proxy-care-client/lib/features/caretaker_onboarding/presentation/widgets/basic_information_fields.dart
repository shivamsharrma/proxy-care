import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/basic_information_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_field_error_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_value_labels.dart';
import 'package:proxy_care_client/shared/widgets/choice_field.dart';
import 'package:proxy_care_client/shared/widgets/leave_focus_listener.dart';

class BasicInformationFullNameField extends ConsumerWidget {
  const BasicInformationFullNameField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fullNameError = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.fullNameError));
    final basicInformationFormController = ref.read(basicInformationFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => basicInformationFormController.leave(BasicInformationField.fullName),
      child: Semantics(
        identifier: 'basicInformation.fullName',
        child: PcTextField(
          label: l10n.caretakerBasicInfoNameLabel,
          isRequired: true,
          controller: textEditingController,
          helper: l10n.caretakerBasicInfoNameHelper,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          error: fullNameError == null ? null : l10n.basicInformationFieldErrorMessage(fullNameError),
          onChanged: basicInformationFormController.editFullName,
        ),
      ),
    );
  }
}

class BasicInformationAgeField extends ConsumerWidget {
  const BasicInformationAgeField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ageError = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.ageError));
    final basicInformationFormController = ref.read(basicInformationFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => basicInformationFormController.leave(BasicInformationField.age),
      child: Semantics(
        identifier: 'basicInformation.age',
        child: PcTextField(
          label: l10n.caretakerBasicInfoAgeLabel,
          isRequired: true,
          controller: textEditingController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: BasicInformationRules.ageMaxDigits),
          error: ageError == null ? null : l10n.basicInformationFieldErrorMessage(ageError),
          onChanged: basicInformationFormController.editAge,
        ),
      ),
    );
  }
}

class BasicInformationEmailField extends ConsumerWidget {
  const BasicInformationEmailField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final emailError = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.emailError));
    final basicInformationFormController = ref.read(basicInformationFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => basicInformationFormController.leave(BasicInformationField.email),
      child: Semantics(
        identifier: 'basicInformation.email',
        child: PcTextField(
          label: l10n.caretakerBasicInfoEmailLabel,
          isRequired: true,
          controller: textEditingController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.emailMaxLength)],
          error: emailError == null ? null : l10n.basicInformationFieldErrorMessage(emailError),
          onChanged: basicInformationFormController.editEmail,
        ),
      ),
    );
  }
}

class BasicInformationAddressField extends ConsumerWidget {
  const BasicInformationAddressField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressError = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.addressError));
    final basicInformationFormController = ref.read(basicInformationFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => basicInformationFormController.leave(BasicInformationField.address),
      child: Semantics(
        identifier: 'basicInformation.address',
        child: PcTextField(
          label: l10n.caretakerBasicInfoAddressLabel,
          isRequired: true,
          multiline: true,
          controller: textEditingController,
          inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.addressMaxLength)],
          autofillHints: const [AutofillHints.fullStreetAddress],
          error: addressError == null ? null : l10n.basicInformationFieldErrorMessage(addressError),
          onChanged: basicInformationFormController.editAddress,
        ),
      ),
    );
  }
}

class BasicInformationOccupationField extends ConsumerWidget {
  const BasicInformationOccupationField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      identifier: 'basicInformation.occupation',
      child: PcTextField(
        label: l10n.caretakerBasicInfoOccupationLabel,
        controller: textEditingController,
        textInputAction: TextInputAction.next,
        inputFormatters: [LengthLimitingTextInputFormatter(BasicInformationRules.occupationMaxLength)],
        onChanged: ref.read(basicInformationFormProvider.notifier).editOccupation,
      ),
    );
  }
}

class BasicInformationSexField extends ConsumerWidget {
  const BasicInformationSexField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sex = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.sex));
    return ChoiceField(
      label: l10n.caretakerBasicInfoSexLabel,
      child: ChoiceChips<Sex>(
        options: Sex.values,
        selected: sex,
        labelOf: l10n.caretakerSexLabel,
        onTap: ref.read(basicInformationFormProvider.notifier).chooseSex,
        idPrefix: 'basicInformation.sex',
      ),
    );
  }
}

/// The number the person signed in with: shown, never edited.
class BasicInformationContactNumberField extends StatelessWidget {
  const BasicInformationContactNumberField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'basicInformation.contactNumber',
      child: PcTextField(label: AppLocalizations.of(context).caretakerBasicInfoContactLabel, controller: textEditingController, readOnly: true),
    );
  }
}

class BasicInformationMaritalStatusField extends ConsumerWidget {
  const BasicInformationMaritalStatusField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final maritalStatus = ref.watch(basicInformationFormProvider.select((basicInformationFormState) => basicInformationFormState.requireValue.maritalStatus));
    return ChoiceField(
      label: l10n.caretakerBasicInfoMaritalLabel,
      child: ChoiceChips<MaritalStatus>(
        options: MaritalStatus.values,
        selected: maritalStatus,
        labelOf: l10n.maritalStatusLabel,
        onTap: ref.read(basicInformationFormProvider.notifier).toggleMaritalStatus,
        idPrefix: 'basicInformation.maritalStatus',
      ),
    );
  }
}

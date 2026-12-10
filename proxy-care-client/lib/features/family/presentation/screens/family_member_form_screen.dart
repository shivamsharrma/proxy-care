import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_form_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_load_scaffold.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/routes/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_member_form_controller.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_failure_messages.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/family_member_fields.dart';

/// 05 Add family member (User app): a new member, or the linked member
/// [patientId] pre-filled for editing. Save family member saves and opens
/// Family linked.
///
/// Back: while editing, or adding another member, to Family linked
/// (discarding the changes); while adding the first member, to User
/// profile.
class FamilyMemberFormScreen extends ConsumerWidget {
  const FamilyMemberFormScreen({super.key, this.patientId});

  /// The member to edit; null adds a new one.
  final String? patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final familyMemberFormProviderForPatient = familyMemberFormProvider(patientId);
    final title = patientId == null ? l10n.familyMemberAddTitle : l10n.familyMemberEditTitle;
    void back() => context.go(patientId == null ? FamilyRoutes.profile.location() : FamilyRoutes.familyLinked.location());
    return ref
        .watch(familyMemberFormProviderForPatient)
        .when(
          data: (_) => _FamilyMemberForm(patientId: patientId),
          loading: () => OnboardingLoadScaffold.loading(title: title, onBack: back),
          error: (_, _) => OnboardingLoadScaffold.failed(
            title: title,
            onBack: back,
            message: l10n.familyMemberLoadError,
            retryLabel: l10n.familyMemberRetry,
            onRetry: () => ref.invalidate(familyMemberFormProviderForPatient),
          ),
        );
  }
}

class _FamilyMemberForm extends ConsumerStatefulWidget {
  const _FamilyMemberForm({required this.patientId});

  final String? patientId;

  @override
  ConsumerState<_FamilyMemberForm> createState() => _FamilyMemberFormState();
}

class _FamilyMemberFormState extends ConsumerState<_FamilyMemberForm> {
  late final FamilyMemberFormState _initialFormState = ref.read(familyMemberFormProvider(widget.patientId)).requireValue;
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.age);
  late final TextEditingController _countryCodeController = TextEditingController(text: IndianMobileNumber.countryCode);
  late final TextEditingController _mobileController = TextEditingController(text: _initialFormState.mobile);
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.address);
  late final TextEditingController _healthNotesController = TextEditingController(text: _initialFormState.healthNotes);

  @override
  void dispose() {
    for (final textEditingController in [
      _fullNameController,
      _ageController,
      _countryCodeController,
      _mobileController,
      _addressController,
      _healthNotesController,
    ]) {
      textEditingController.dispose();
    }
    super.dispose();
  }

  Future<void> _saveFamilyMember() async {
    final isSaved = await ref.read(familyMemberFormProvider(widget.patientId).notifier).save();
    if (!mounted || !isSaved) return;
    context.go(FamilyRoutes.familyLinked.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final familyMemberFormProviderForPatient = familyMemberFormProvider(widget.patientId);
    final familyMemberFormState = ref.watch(familyMemberFormProviderForPatient).requireValue;
    final saveFailure = familyMemberFormState.saveFailure;
    final backsToFamilyLinked = familyMemberFormState.isEditing || familyMemberFormState.hasFamilyMember;
    return OnboardingScaffold(
      title: familyMemberFormState.isEditing ? l10n.familyMemberEditTitle : l10n.familyMemberAddTitle,
      onBack: () => context.go(backsToFamilyLinked ? FamilyRoutes.familyLinked.location() : FamilyRoutes.profile.location()),
      body: OnboardingFormBody(
        heading: l10n.familyMemberHeading,
        fields: [
          FamilyMemberRelationField(patientId: widget.patientId),
          FamilyMemberFullNameField(patientId: widget.patientId, textEditingController: _fullNameController),
          FamilyMemberAgeField(patientId: widget.patientId, textEditingController: _ageController),
          FamilyMemberSexField(patientId: widget.patientId),
          FamilyMemberMobileField(patientId: widget.patientId, countryCodeController: _countryCodeController, mobileController: _mobileController),
          FamilyMemberAddressField(patientId: widget.patientId, textEditingController: _addressController),
          FamilyMemberMobilityField(patientId: widget.patientId),
          FamilyMemberHealthNotesField(patientId: widget.patientId, textEditingController: _healthNotesController),
        ],
        failureMessage: saveFailure == null ? null : l10n.saveFailureMessage(saveFailure),
      ),
      actions: [
        Semantics(
          identifier: 'familyMember.save',
          child: PcButton(
            label: l10n.familyMemberSave,
            fullWidth: true,
            loading: familyMemberFormState.isSaving,
            onPressed: familyMemberFormState.canSave ? _saveFamilyMember : null,
          ),
        ),
      ],
    );
  }
}

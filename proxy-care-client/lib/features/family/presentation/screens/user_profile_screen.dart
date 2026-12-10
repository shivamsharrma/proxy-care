import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_form_body.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_load_scaffold.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/routes/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/user_profile_form_controller.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_failure_messages.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/user_profile_fields.dart';

/// 04 User profile (User app): full name, sex, optional age, the verified
/// mobile (read-only) and address. Continue saves and moves on to Add
/// family member. A saved profile pre-fills the form. Back leaves the app.
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(userProfileFormProvider)
        .when(
          data: (_) => const _UserProfileForm(),
          loading: () => OnboardingLoadScaffold.loading(title: l10n.userProfileTitle),
          error: (_, _) => OnboardingLoadScaffold.failed(
            title: l10n.userProfileTitle,
            message: l10n.userProfileLoadError,
            retryLabel: l10n.userProfileRetry,
            onRetry: () => ref.invalidate(userProfileFormProvider),
          ),
        );
  }
}

class _UserProfileForm extends ConsumerStatefulWidget {
  const _UserProfileForm();

  @override
  ConsumerState<_UserProfileForm> createState() => _UserProfileFormState();
}

class _UserProfileFormState extends ConsumerState<_UserProfileForm> {
  late final UserProfileFormState _initialFormState = ref.read(userProfileFormProvider).requireValue;
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.age);
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.address);
  late final TextEditingController _verifiedMobileController = TextEditingController(text: _initialFormState.verifiedMobile?.display ?? '');

  @override
  void dispose() {
    for (final textEditingController in [_fullNameController, _ageController, _addressController, _verifiedMobileController]) {
      textEditingController.dispose();
    }
    super.dispose();
  }

  Future<void> _saveUserProfile() async {
    final savedUserProfile = await ref.read(userProfileFormProvider.notifier).save();
    if (!mounted || savedUserProfile == null) return;
    context.go(savedUserProfile.hasFamilyMember ? FamilyRoutes.familyLinked.location() : FamilyRoutes.addMember.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userProfileFormState = ref.watch(userProfileFormProvider).requireValue;
    final saveFailure = userProfileFormState.saveFailure;
    return OnboardingScaffold(
      title: l10n.userProfileTitle,
      body: OnboardingFormBody(
        heading: l10n.userProfileHeading,
        description: l10n.userProfileBody,
        fields: [
          UserProfileFullNameField(textEditingController: _fullNameController),
          const UserProfileSexField(),
          UserProfileAgeField(textEditingController: _ageController),
          UserProfileVerifiedMobileField(textEditingController: _verifiedMobileController),
          UserProfileAddressField(textEditingController: _addressController),
        ],
        failureMessage: saveFailure == null ? null : l10n.saveFailureMessage(saveFailure),
      ),
      actions: [
        Semantics(
          identifier: 'userProfile.continue',
          child: PcButton(
            label: l10n.userProfileContinue,
            fullWidth: true,
            loading: userProfileFormState.isSaving,
            onPressed: userProfileFormState.canSave ? _saveUserProfile : null,
          ),
        ),
      ],
    );
  }
}

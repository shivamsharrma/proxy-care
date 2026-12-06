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
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/user_profile_form_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_value_labels.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_failure_messages.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/user_profile_fields.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';

/// 04 User profile (User app): full name, sex, optional age, the verified
/// mobile (read-only) and address. Continue saves and moves on to Add
/// family member. A saved profile pre-fills the form. Back leaves the app.
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    OnboardingScaffold scaffoldOf(Widget body) => OnboardingScaffold(title: l10n.userProfileTitle, body: body);
    return ref
        .watch(userProfileFormProvider)
        .when(
          data: (_) => const _UserProfileForm(),
          loading: () => scaffoldOf(const Center(child: CircularProgressIndicator())),
          error: (_, _) => scaffoldOf(
            LoadFailed(
              message: l10n.userProfileLoadError,
              retryLabel: l10n.userProfileRetry,
              onRetry: () => ref.invalidate(userProfileFormProvider),
            ),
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
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.draft.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.draft.age);
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.draft.address);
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
    final form = ref.watch(userProfileFormProvider).requireValue;
    final userProfileFormController = ref.read(userProfileFormProvider.notifier);
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.saveFailureMessage(saveFailure);
    return OnboardingScaffold(
      title: l10n.userProfileTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(),
          const SizedBox(height: PcSpacing.space6),
          UserProfileFullNameField(textEditingController: _fullNameController),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.userProfileSexLabel,
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.draft.sex,
              labelOf: l10n.sexLabel,
              onTap: userProfileFormController.chooseSex,
              idPrefix: 'userProfile.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          UserProfileAgeField(textEditingController: _ageController),
          const SizedBox(height: PcSpacing.space4),
          _VerifiedMobileField(textEditingController: _verifiedMobileController),
          const SizedBox(height: PcSpacing.space4),
          UserProfileAddressField(textEditingController: _addressController),
          if (failureMessage != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(message: failureMessage, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'userProfile.continue',
          child: PcButton(
            label: l10n.userProfileContinue,
            fullWidth: true,
            loading: form.isSaving,
            onPressed: form.canSave ? _saveUserProfile : null,
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.userProfileHeading, style: PcTypeScale.h2.copyWith(color: colors.text)),
        const SizedBox(height: PcSpacing.space2),
        Text(l10n.userProfileBody, style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted)),
      ],
    );
  }
}

/// The number the person signed in with: read-only, with a "Verified"
/// badge.
class _VerifiedMobileField extends StatelessWidget {
  const _VerifiedMobileField({required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      identifier: 'userProfile.mobile',
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PcTextField(label: l10n.userProfileMobileLabel, controller: textEditingController, readOnly: true),
          const SizedBox(height: PcSpacing.space2),
          PcStatusBadge(label: l10n.userProfileMobileVerified, tone: PcTone.success),
        ],
      ),
    );
  }
}

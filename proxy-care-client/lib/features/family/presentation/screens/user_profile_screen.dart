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
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';
import 'package:proxy_care_client/features/family/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/user_profile_form_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/family_labels.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/leave_focus_listener.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';

/// 04 User profile (User app): full name, sex, optional age, the verified
/// mobile (read-only) and address. Continue saves and moves on to Add
/// family member. A saved profile pre-fills the form. Back leaves the app.
class UserProfileScreen extends ConsumerWidget {
  /// Creates the screen.
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(userProfileFormProvider);
    if (form.hasValue) return const _UserProfileForm();
    final failed = !form.isLoading && form.hasError;
    return OnboardingScaffold(
      title: l10n.userProfileTitle,
      body: failed
          ? LoadFailed(
              message: l10n.userProfileLoadError,
              retryLabel: l10n.userProfileRetry,
              onRetry: () => ref.invalidate(userProfileFormProvider),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _UserProfileForm extends ConsumerStatefulWidget {
  const _UserProfileForm();

  @override
  ConsumerState<_UserProfileForm> createState() => _UserProfileFormState();
}

class _UserProfileFormState extends ConsumerState<_UserProfileForm> {
  late final UserProfileFormState _initial = ref.read(userProfileFormProvider).requireValue;
  late final TextEditingController _fullName = TextEditingController(text: _initial.fullName);
  late final TextEditingController _age = TextEditingController(text: _initial.age);
  late final TextEditingController _address = TextEditingController(text: _initial.address);
  late final TextEditingController _mobile = TextEditingController(text: _initial.verifiedMobile?.display ?? '');

  @override
  void dispose() {
    _fullName.dispose();
    _age.dispose();
    _address.dispose();
    _mobile.dispose();
    super.dispose();
  }

  UserProfileFormController get _controller => ref.read(userProfileFormProvider.notifier);

  Future<void> _save() async {
    final saved = await _controller.save();
    if (!mounted || saved == null) return;
    context.go(saved.hasFamilyMember ? FamilyRoutes.familyLinked.location() : FamilyRoutes.addMember.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(userProfileFormProvider).requireValue;
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.saveFailureMessage(saveFailure);
    return OnboardingScaffold(
      title: l10n.userProfileTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(),
          const SizedBox(height: PcSpacing.space6),
          _fullNameField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.userProfileSexLabel,
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.sex,
              labelOf: l10n.sexLabel,
              onTap: _controller.chooseSex,
              idPrefix: 'userProfile.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          _ageField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _VerifiedMobileField(controller: _mobile),
          const SizedBox(height: PcSpacing.space4),
          _addressField(l10n, form),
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
            onPressed: form.canSave ? _save : null,
          ),
        ),
      ],
    );
  }

  Widget _fullNameField(AppLocalizations l10n, UserProfileFormState form) {
    final problem = form.fullNameError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(UserProfileField.fullName),
      child: Semantics(
        identifier: 'userProfile.fullName',
        child: PcTextField(
          label: l10n.userProfileNameLabel,
          isRequired: true,
          controller: _fullName,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          error: problem == null
              ? null
              : l10n.nameProblemMessage(
                  problem,
                  missing: l10n.userProfileNameMissing,
                  minLength: UserProfileRules.nameMinLength,
                  maxLength: UserProfileRules.nameMaxLength,
                ),
          onChanged: _controller.editFullName,
        ),
      ),
    );
  }

  Widget _ageField(AppLocalizations l10n, UserProfileFormState form) {
    final problem = form.ageError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(UserProfileField.age),
      child: Semantics(
        identifier: 'userProfile.age',
        child: PcTextField(
          label: l10n.userProfileAgeLabel,
          controller: _age,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: AgeRule.maxDigits),
          // The age is optional, so the only problem is the range.
          error: problem == null ? null : l10n.familyAgeOutOfRange(UserProfileRules.age.min, UserProfileRules.age.max),
          onChanged: _controller.editAge,
        ),
      ),
    );
  }

  Widget _addressField(AppLocalizations l10n, UserProfileFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(UserProfileField.address),
      child: Semantics(
        identifier: 'userProfile.address',
        child: PcTextField(
          label: l10n.userProfileAddressLabel,
          isRequired: true,
          multiline: true,
          controller: _address,
          inputFormatters: [LengthLimitingTextInputFormatter(UserProfileRules.addressMaxLength)],
          autofillHints: const [AutofillHints.fullStreetAddress],
          error: form.showsAddressMissing ? l10n.userProfileAddressMissing : null,
          onChanged: _controller.editAddress,
        ),
      ),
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
  const _VerifiedMobileField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      identifier: 'userProfile.mobile',
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PcTextField(label: l10n.userProfileMobileLabel, controller: controller, readOnly: true),
          const SizedBox(height: PcSpacing.space2),
          PcStatusBadge(label: l10n.userProfileMobileVerified, tone: PcTone.success),
        ],
      ),
    );
  }
}

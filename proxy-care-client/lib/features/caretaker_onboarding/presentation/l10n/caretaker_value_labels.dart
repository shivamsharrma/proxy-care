import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';

/// The words the caretaker screens show for their enum values.
extension CaretakerValueLabels on AppLocalizations {
  /// "Female", "Male" or "Other" (the same words as the User app).
  String caretakerSexLabel(Sex sex) => switch (sex) {
    Sex.FEMALE => familySexFemale,
    Sex.MALE => familySexMale,
    Sex.OTHER => familySexOther,
  };

  /// "Single" or "Married".
  String maritalStatusLabel(MaritalStatus status) => switch (status) {
    MaritalStatus.SINGLE => caretakerMaritalSingle,
    MaritalStatus.MARRIED => caretakerMaritalMarried,
  };

  /// The checklist name of [step].
  String kycStepLabel(KycStep step) => switch (step) {
    KycStep.MOBILE_NUMBER => caretakerStepMobileNumber,
    KycStep.BASIC_INFORMATION => caretakerStepBasicInformation,
    KycStep.PHOTO_AND_VIDEO_KYC => caretakerStepPhotoKyc,
    KycStep.PAYOUT_ACCOUNT => caretakerStepPayoutAccount,
  };

  /// "Done", "Current" or "To do".
  String kycStepStateLabel(KycStepState state) => switch (state) {
    KycStepState.DONE => caretakerStepDone,
    KycStepState.CURRENT => caretakerStepCurrent,
    KycStepState.TODO => caretakerStepTodo,
  };
}

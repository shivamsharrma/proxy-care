import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/formatting/india_display_formatters.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/vkyc_booking_window.dart';

/// The caretaker screens' words for their values and rule problems.
extension CaretakerLabels on AppLocalizations {
  /// "Female", "Male" or "Other" (the same words as the User app).
  String caretakerSexLabel(Sex sex) => switch (sex) {
    Sex.female => familySexFemale,
    Sex.male => familySexMale,
    Sex.other => familySexOther,
  };

  /// "Single" or "Married".
  String maritalStatusLabel(MaritalStatus status) => switch (status) {
    MaritalStatus.single => caretakerMaritalSingle,
    MaritalStatus.married => caretakerMaritalMarried,
  };

  /// The checklist name of [step].
  String kycStepLabel(KycStep step) => switch (step) {
    KycStep.mobileNumber => caretakerStepMobileNumber,
    KycStep.basicInformation => caretakerStepBasicInformation,
    KycStep.photoAndVideoKyc => caretakerStepPhotoKyc,
    KycStep.payoutAccount || KycStep.unknown => caretakerStepPayoutAccount,
  };

  /// "Done", "Current" or "To do".
  String kycStepStateLabel(KycStepState state) => switch (state) {
    KycStepState.done => caretakerStepDone,
    KycStepState.current => caretakerStepCurrent,
    KycStepState.todo => caretakerStepTodo,
  };

  /// The message for a name [problem]; [missing] is the field's own
  /// "Enter …".
  String caretakerNameProblem(PersonNameProblem problem, {required String missing, required int minLength, required int maxLength}) => switch (problem) {
    PersonNameProblem.missing => missing,
    PersonNameProblem.tooShort => familyNameTooShort(minLength),
    PersonNameProblem.tooLong => familyNameTooLong(maxLength),
    PersonNameProblem.invalidCharacters => familyNameInvalid,
  };

  /// The message for a failed save: "No internet connection…" when
  /// offline, the general message otherwise.
  String? caretakerSaveFailure(AppFailure failure) => failure is NetworkFailure && !failure.isTimeout ? caretakerErrorNoInternet : failureMessage(failure);

  /// A call time in India time, e.g. "Tomorrow, 11:00 AM"; days after
  /// the day after tomorrow show their date ("Fri, 4 Dec, 11:00 AM").
  String callTimeLabel(DateTime callAt, {required DateTime now, required IndiaDisplayFormatters formatters, VkycBookingWindow window = const VkycBookingWindow()}) =>
      caretakerCallAt(callDayLabel(window.dayOf(callAt), now: now, formatters: formatters, window: window), formatters.clockTimeInZone(callAt));

  /// "Today", "Tomorrow", "Day after tomorrow" or the date of the civil
  /// [day], relative to [now] in India time.
  String callDayLabel(DateTime day, {required DateTime now, required IndiaDisplayFormatters formatters, VkycBookingWindow window = const VkycBookingWindow()}) =>
      switch (day.difference(window.dayOf(now)).inDays) {
        0 => caretakerDayToday,
        1 => caretakerDayTomorrow,
        2 => caretakerDayAfterTomorrow,
        _ => formatters.shortCivilDate(day),
      };
}

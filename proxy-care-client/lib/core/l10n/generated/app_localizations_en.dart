// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get errorNetwork => 'Unable to connect. Please check your internet connection.';

  @override
  String get errorTimeout => 'The request took too long. Please try again.';

  @override
  String get errorUnauthenticated => 'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested information could not be found.';

  @override
  String get errorValidation => 'Please check the entered information.';

  @override
  String get errorConflict => 'This information has changed. Please refresh and try again.';

  @override
  String get errorBusinessRule => 'This action cannot be completed at the moment.';

  @override
  String get errorRateLimited => 'Too many requests. Please try again later.';

  @override
  String get errorServer => 'Something went wrong on our end. Please try again later.';

  @override
  String get errorServiceUnavailable => 'The service is temporarily unavailable. Please try again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get a11yBack => 'Back';

  @override
  String get a11yClose => 'Close';

  @override
  String get a11yOtpField => 'One-time code';

  @override
  String a11yOtpDigit(int position, int length) {
    return 'Digit $position of $length';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String a11yStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get a11yLanguageToggle => 'App language';

  @override
  String get welcomeTitle => 'Welcome to Proxy Care';

  @override
  String get welcomeUserSubtitle => 'Hospital visits for your family, handled with care.';

  @override
  String get welcomeUserValueCompanion => 'A trained caretaker takes your family member to hospital and back.';

  @override
  String get welcomeUserValueUpdates => 'Follow the visit live, from pickup to drop-off.';

  @override
  String get welcomeUserValuePayments => 'Pay securely for the visit and hospital services.';

  @override
  String get welcomeCaretakerSubtitle => 'Earn by helping patients reach their hospital visits.';

  @override
  String get welcomeCaretakerValueEarn => 'Earn for every hospital visit you complete.';

  @override
  String get welcomeCaretakerValueFlexible => 'Go online when it suits you and accept visits near you.';

  @override
  String get welcomeCaretakerValuePayouts => 'Get paid straight to your bank account.';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get welcomeTermsLink => 'Terms';

  @override
  String get welcomePrivacyLink => 'Privacy';

  @override
  String get mobileNumberTitle => 'Mobile number';

  @override
  String get mobileNumberHeading => 'Enter your mobile number';

  @override
  String get mobileNumberBody => 'We\'ll send a 6-digit code by SMS to verify it.';

  @override
  String get mobileNumberCountryCodeLabel => 'Code';

  @override
  String get mobileNumberFieldLabel => 'Mobile number';

  @override
  String get mobileNumberInvalid => 'Enter a valid 10-digit mobile number';

  @override
  String get mobileNumberSendOtp => 'Send OTP';

  @override
  String get mobileNumberErrorNoInternet => 'No internet connection. Check your connection and try again.';

  @override
  String get mobileNumberErrorSendFailed => 'Couldn\'t send the code. Please try again.';

  @override
  String get mobileNumberErrorRateLimited => 'Too many attempts. Try again in a few minutes.';

  @override
  String get mobileNumberSessionExpired => 'Your session has expired. Please sign in again.';

  @override
  String get verifyOtpTitle => 'Verify OTP';

  @override
  String get verifyOtpHeading => 'Enter the 6-digit code';

  @override
  String verifyOtpSentTo(String phone) {
    return 'We sent a code to $phone';
  }

  @override
  String verifyOtpResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get verifyOtpResendSms => 'Resend SMS';

  @override
  String get verifyOtpChangeNumber => 'Change number';

  @override
  String get verifyOtpVerify => 'Verify';

  @override
  String get verifyOtpVerifying => 'Verifying';

  @override
  String get verifyOtpWrongCode => 'That code is incorrect. Please try again.';

  @override
  String get verifyOtpErrorNoInternet => 'No internet connection. Check your connection and try again.';

  @override
  String get verifyOtpErrorFailed => 'Couldn\'t verify the code. Please try again.';

  @override
  String get verifyOtpErrorResendFailed => 'Couldn\'t send a new code. Please try again.';

  @override
  String get verifyOtpErrorRateLimited => 'Too many attempts. Try again in a few minutes.';

  @override
  String get verifyOtpNewCodeSent => 'New code sent';

  @override
  String get sessionStartLoading => 'Setting up your account…';

  @override
  String get sessionStartErrorTitle => 'We couldn\'t load your account';

  @override
  String get sessionStartRetry => 'Try again';

  @override
  String get onboardingOfflineBanner => 'You\'re offline. Actions that need the internet won\'t work until you reconnect.';

  @override
  String get onboardingPlaceholderBody => 'This screen is being built.';

  @override
  String get familyHomePlaceholderTitle => 'Home';

  @override
  String get caretakerHomePlaceholderTitle => 'Home';

  @override
  String get familySexFemale => 'Female';

  @override
  String get familySexMale => 'Male';

  @override
  String get familySexOther => 'Other';

  @override
  String familyNameTooShort(int min) {
    return 'Name must have at least $min characters';
  }

  @override
  String familyNameTooLong(int max) {
    return 'Name can have at most $max characters';
  }

  @override
  String get familyNameInvalid => 'Name can only contain letters';

  @override
  String familyAgeOutOfRange(int min, int max) {
    return 'Enter an age between $min and $max';
  }

  @override
  String get familyErrorNoInternet => 'No internet connection. Check your connection and try again.';

  @override
  String get userProfileTitle => 'Your profile';

  @override
  String get userProfileHeading => 'Tell us about yourself';

  @override
  String get userProfileBody => 'This helps us know who is booking and where you live.';

  @override
  String get userProfileNameLabel => 'Full name';

  @override
  String get userProfileNameMissing => 'Enter your full name';

  @override
  String get userProfileSexLabel => 'Sex *';

  @override
  String get userProfileAgeLabel => 'Age';

  @override
  String get userProfileMobileLabel => 'Mobile number';

  @override
  String get userProfileMobileVerified => 'Verified';

  @override
  String get userProfileAddressLabel => 'Address';

  @override
  String get userProfileAddressMissing => 'Enter your address';

  @override
  String get userProfileContinue => 'Continue';

  @override
  String get userProfileLoadError => 'Couldn\'t load your profile. Try again.';

  @override
  String get userProfileRetry => 'Retry';

  @override
  String get familyMemberAddTitle => 'Add family member';

  @override
  String get familyMemberEditTitle => 'Edit family member';

  @override
  String get familyMemberHeading => 'Who needs a caretaker?';

  @override
  String get familyMemberRelationLabel => 'Relation *';

  @override
  String get familyRelationFather => 'Father';

  @override
  String get familyRelationMother => 'Mother';

  @override
  String get familyRelationSpouse => 'Spouse';

  @override
  String get familyRelationGrandparent => 'Grandparent';

  @override
  String get familyRelationSibling => 'Sibling';

  @override
  String get familyRelationOther => 'Other';

  @override
  String get familyMemberRelationMissing => 'Choose how this person is related';

  @override
  String get familyMemberNameLabel => 'Full name';

  @override
  String get familyMemberNameMissing => 'Enter their full name';

  @override
  String get familyMemberAgeLabel => 'Age';

  @override
  String get familyMemberAgeMissing => 'Enter their age';

  @override
  String get familyMemberSexLabel => 'Sex *';

  @override
  String get familyMemberSexMissing => 'Choose their sex';

  @override
  String get familyMemberMobileLabel => 'Mobile';

  @override
  String get familyMemberMobileHelper => 'This number receives the pickup code when the caretaker arrives.';

  @override
  String get familyMemberMobileInvalid => 'Enter a valid 10-digit mobile number';

  @override
  String get familyMemberAddressLabel => 'Address';

  @override
  String get familyMemberAddressMissing => 'Enter their address';

  @override
  String get familyMemberMobilityLabel => 'How do they move around? *';

  @override
  String get familyMobilityAmbulatory => 'Walks on own';

  @override
  String get familyMobilityWheelchair => 'Wheelchair';

  @override
  String get familyMobilityBedridden => 'Bedridden';

  @override
  String get familyMemberMobilityMissing => 'Choose how they move around';

  @override
  String get familyMemberHealthNotesLabel => 'Health notes';

  @override
  String get familyMemberHealthNotesHelper => 'Anything the caretaker should know, such as diabetes or help on stairs.';

  @override
  String familyMemberHealthNotesCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get familyMemberSave => 'Save family member';

  @override
  String get familyMemberLoadError => 'Couldn\'t load this form. Try again.';

  @override
  String get familyMemberRetry => 'Retry';

  @override
  String get familyLinkedTitle => 'Your family';

  @override
  String get familyLinkedHeading => 'Family linked';

  @override
  String get familyLinkedPayNote => 'You only pay when we ask, for the services used on a visit.';

  @override
  String get familyLinkedAddAnother => 'Add another';

  @override
  String get familyLinkedBook => 'Book a caretaker';

  @override
  String get familyLinkedLoadError => 'Couldn\'t load your family. Try again.';

  @override
  String get familyLinkedRetry => 'Retry';

  @override
  String familyPatientDetails(String relation, int age, String sex) {
    return '$relation · $age · $sex';
  }

  @override
  String a11yFamilyEditMember(String name) {
    return 'Edit $name';
  }

  @override
  String get a11yFamilyLoading => 'Loading your family';

  @override
  String get caretakerRetry => 'Retry';

  @override
  String get caretakerErrorNoInternet => 'No internet connection. Check your connection and try again.';

  @override
  String caretakerStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get caretakerStepMobileNumber => 'Mobile number';

  @override
  String get caretakerStepBasicInformation => 'Basic information';

  @override
  String get caretakerStepPhotoKyc => 'Photo & video KYC';

  @override
  String get caretakerStepPayoutAccount => 'Payout account';

  @override
  String get caretakerStepDone => 'Done';

  @override
  String get caretakerStepCurrent => 'Current';

  @override
  String get caretakerStepTodo => 'To do';

  @override
  String get caretakerChecklistTitle => 'KYC checklist';

  @override
  String get caretakerChecklistHeading => 'Finish your KYC';

  @override
  String get caretakerChecklistBody => 'Complete these steps so we can review your application. You can stop and continue any time.';

  @override
  String get caretakerChecklistContinue => 'Continue';

  @override
  String get caretakerChecklistLoadError => 'Couldn\'t load your progress. Try again.';

  @override
  String get caretakerBasicInfoTitle => 'Basic information';

  @override
  String get caretakerBasicInfoHeading => 'Tell us about yourself';

  @override
  String get caretakerBasicInfoNameLabel => 'Full name (as on Aadhaar)';

  @override
  String get caretakerBasicInfoNameHelper => 'Enter your name exactly as it appears on your Aadhaar';

  @override
  String get caretakerBasicInfoNameMissing => 'Enter your full name as on Aadhaar';

  @override
  String get caretakerBasicInfoSexLabel => 'Sex *';

  @override
  String get caretakerBasicInfoAgeLabel => 'Age';

  @override
  String get caretakerBasicInfoAgeMissing => 'Enter your age';

  @override
  String get caretakerBasicInfoAgeUnderage => 'You must be at least 18 to sign up';

  @override
  String get caretakerBasicInfoEmailLabel => 'Email';

  @override
  String get caretakerBasicInfoEmailMissing => 'Enter your email address';

  @override
  String get caretakerBasicInfoEmailInvalid => 'Enter a valid email address';

  @override
  String get caretakerBasicInfoEmailInUse => 'This email is already in use';

  @override
  String get caretakerBasicInfoContactLabel => 'Contact number';

  @override
  String get caretakerBasicInfoAddressLabel => 'Residential address';

  @override
  String get caretakerBasicInfoAddressMissing => 'Enter your residential address';

  @override
  String get caretakerBasicInfoOccupationLabel => 'Occupation';

  @override
  String get caretakerBasicInfoMaritalLabel => 'Marital status';

  @override
  String get caretakerMaritalSingle => 'Single';

  @override
  String get caretakerMaritalMarried => 'Married';

  @override
  String get caretakerBasicInfoSave => 'Save and continue';

  @override
  String caretakerBasicInfoFieldsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count required fields left',
      one: '1 required field left',
    );
    return '$_temp0';
  }

  @override
  String get caretakerBasicInfoLoadError => 'Couldn\'t load your details. Try again.';

  @override
  String get caretakerPhotoTitle => 'Photo & identity check';

  @override
  String get caretakerPhotoHeading => 'Your profile photo';

  @override
  String get caretakerPhotoGuidance => 'Take an upper-body photo facing the camera, in good light, with nothing covering your face.';

  @override
  String get caretakerPhotoTake => 'Take photo';

  @override
  String get caretakerPhotoRetake => 'Retake';

  @override
  String get caretakerPhotoUse => 'Use photo';

  @override
  String get caretakerPhotoCancel => 'Cancel';

  @override
  String get caretakerPhotoReplace => 'Retake photo';

  @override
  String get caretakerPhotoPermissionDenied => 'Allow camera access to take your photo';

  @override
  String get caretakerPhotoOpenSettings => 'Open settings';

  @override
  String get caretakerPhotoCameraUnavailable => 'The camera couldn\'t be opened. Check that this device has a camera and no other app is using it.';

  @override
  String get caretakerPhotoUploadFailed => 'Photo upload failed. Please try again.';

  @override
  String get caretakerPhotoUploading => 'Uploading your photo…';

  @override
  String get caretakerCallHeading => 'Video KYC call';

  @override
  String get caretakerCallBody => 'Pick a time for a short video call to confirm your identity.';

  @override
  String get caretakerCallTimeLabel => 'Call time';

  @override
  String get caretakerCallChoose => 'Choose a time';

  @override
  String get caretakerCallChange => 'Change time';

  @override
  String get caretakerCallTimeInPast => 'Choose a time in the future';

  @override
  String get caretakerPhotoBook => 'Book call';

  @override
  String get caretakerPhotoMissingBoth => 'Take your photo and choose a time for your video call';

  @override
  String get caretakerPhotoMissingPhoto => 'Take your photo';

  @override
  String get caretakerPhotoMissingTime => 'Choose a time for your video call';

  @override
  String get caretakerPickerTitle => 'Choose a call time';

  @override
  String get caretakerPickerZoneNote => 'Times are in India time (IST).';

  @override
  String get caretakerPickerConfirm => 'Confirm time';

  @override
  String get caretakerDayToday => 'Today';

  @override
  String get caretakerDayTomorrow => 'Tomorrow';

  @override
  String get caretakerDayAfterTomorrow => 'Day after tomorrow';

  @override
  String caretakerCallAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get caretakerPayoutTitle => 'Payout account';

  @override
  String get caretakerPayoutHeading => 'Where should we pay you?';

  @override
  String get caretakerPayoutHolderLabel => 'Account holder name';

  @override
  String get caretakerPayoutHolderMissing => 'Enter the account holder\'s name';

  @override
  String get caretakerPayoutAccountLabel => 'Account number';

  @override
  String get caretakerPayoutAccountMissing => 'Enter your account number';

  @override
  String get caretakerPayoutAccountInvalid => 'Enter a valid account number (9 to 18 digits)';

  @override
  String get caretakerPayoutConfirmLabel => 'Re-enter account number';

  @override
  String get caretakerPayoutConfirmMissing => 'Re-enter your account number';

  @override
  String get caretakerPayoutConfirmMismatch => 'Account numbers don\'t match';

  @override
  String get caretakerPayoutIfscLabel => 'IFSC';

  @override
  String get caretakerPayoutIfscMissing => 'Enter the IFSC';

  @override
  String get caretakerPayoutIfscInvalid => 'Enter a valid 11-character IFSC';

  @override
  String get caretakerPayoutIfscNotFound => 'We couldn\'t find this IFSC';

  @override
  String get caretakerPayoutIfscLookupFailed => 'Couldn\'t check this IFSC. Try again.';

  @override
  String get caretakerPayoutBankLabel => 'Bank';

  @override
  String get caretakerPayoutBranchLabel => 'Branch';

  @override
  String get caretakerPayoutDepositNote => 'We\'ll send ₹1 to this account to confirm it.';

  @override
  String get caretakerPayoutSubmit => 'Submit for review';

  @override
  String get caretakerPayoutLoadError => 'Couldn\'t load your bank details. Try again.';

  @override
  String get caretakerReviewTitle => 'Under review';

  @override
  String get caretakerReviewHeading => 'Your application is under review';

  @override
  String get caretakerReviewBody => 'We\'ll let you know as soon as you\'re approved.';

  @override
  String get caretakerReviewRejectedHeading => 'Your application was not approved';

  @override
  String caretakerReviewRejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get caretakerReviewDetailsSubmitted => 'Details submitted';

  @override
  String get caretakerReviewBank => 'Bank account';

  @override
  String get caretakerReviewCall => 'Video KYC call';

  @override
  String get caretakerReviewApproval => 'Approval';

  @override
  String get caretakerReviewStateDone => 'Done';

  @override
  String get caretakerReviewStateConfirming => 'Confirming';

  @override
  String get caretakerReviewStateUpcoming => 'Upcoming';

  @override
  String get caretakerReviewStateToDo => 'To do';

  @override
  String get caretakerReviewStateFailed => 'Failed';

  @override
  String get caretakerReviewStateNotApproved => 'Not approved';

  @override
  String get caretakerReviewStateInProgress => 'In progress';

  @override
  String get caretakerReviewBankConfirming => 'Confirming your account';

  @override
  String get caretakerReviewBankConfirmed => 'Account confirmed';

  @override
  String get caretakerReviewBankDepositFailed => 'We couldn\'t send ₹1 to this account. Check the details and try again.';

  @override
  String get caretakerReviewBankNameMismatch => 'The account holder name doesn\'t match the bank\'s records';

  @override
  String get caretakerReviewBankUnconfirmed => 'We couldn\'t confirm this account. Check the details and try again.';

  @override
  String get caretakerReviewUpdateBank => 'Update bank details';

  @override
  String get caretakerReviewCallNotBooked => 'No call booked';

  @override
  String get caretakerReviewApprovalBody => 'Usually about 24 hours after your call';

  @override
  String get caretakerReviewApprovalWaitingBank => 'Waiting for your bank account to be confirmed';

  @override
  String get caretakerReviewReschedule => 'Reschedule call';

  @override
  String get caretakerReviewRescheduled => 'Call time updated';

  @override
  String get caretakerReviewGoHome => 'Go to home';

  @override
  String get caretakerReviewLoadError => 'Couldn\'t load your status. Try again.';

  @override
  String get a11yCaretakerChecklistLoading => 'Loading your progress';

  @override
  String get a11yCaretakerPhotoEmpty => 'No photo yet';

  @override
  String get a11yCaretakerPhotoTaken => 'Your photo';

  @override
  String get a11yCaretakerIfscLookup => 'Looking up the IFSC';
}

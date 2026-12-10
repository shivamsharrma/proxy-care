import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi')];

  /// Shown when the app cannot reach the server (no connection).
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your internet connection.'**
  String get errorNetwork;

  /// Shown when a request timed out (client timeout, HTTP 408 / 504).
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get errorTimeout;

  /// Shown when the session is missing or expired (HTTP 401, UNAUTHENTICATED).
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthenticated;

  /// Shown when the user may not perform the action (HTTP 403, ACCESS_DENIED).
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to perform this action.'**
  String get errorForbidden;

  /// Shown when the requested resource does not exist (HTTP 404, RESOURCE_NOT_FOUND / PROFILE_NOT_FOUND).
  ///
  /// In en, this message translates to:
  /// **'The requested information could not be found.'**
  String get errorNotFound;

  /// Shown when the backend rejected the entered data (HTTP 400: VALIDATION_FAILED; MALFORMED_REQUEST for an unreadable body or a missing or mistyped parameter; INVALID_PARAMETER for an unsupported HTTP method). Also used next to a field the backend rejected.
  ///
  /// In en, this message translates to:
  /// **'Please check the entered information.'**
  String get errorValidation;

  /// Shown when the data changed on the server meanwhile (HTTP 409, CONCURRENT_MODIFICATION / RESOURCE_ALREADY_EXISTS).
  ///
  /// In en, this message translates to:
  /// **'This information has changed. Please refresh and try again.'**
  String get errorConflict;

  /// Shown when a business rule prevents the action (any HTTP 422, e.g. BUSINESS_RULE_VIOLATION).
  ///
  /// In en, this message translates to:
  /// **'This action cannot be completed at the moment.'**
  String get errorBusinessRule;

  /// Shown when the backend is rate limiting the user (HTTP 429; not sent by the backend today).
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get errorRateLimited;

  /// Shown for server failures (INTERNAL_ERROR, EXTERNAL_SERVICE_ERROR, other 5xx).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again later.'**
  String get errorServer;

  /// Shown when the service is down or overloaded (HTTP 503, EXTERNAL_SERVICE_UNAVAILABLE).
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again.'**
  String get errorServiceUnavailable;

  /// Shown for any error that has no more specific message.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// Screen-reader label of the back button in the top app bar.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get a11yBack;

  /// Screen-reader label of close buttons (top app bar, info tip).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get a11yClose;

  /// Screen-reader label of the one-time code input.
  ///
  /// In en, this message translates to:
  /// **'One-time code'**
  String get a11yOtpField;

  /// Screen-reader label of one cell of the one-time code input.
  ///
  /// In en, this message translates to:
  /// **'Digit {position} of {length}'**
  String a11yOtpDigit(int position, int length);

  /// A duration in whole hours, e.g. the caretaker's booked block ('3 hours').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String durationHours(int count);

  /// Screen-reader label of the step progress bar in multi-step flows.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String a11yStepProgress(int current, int total);

  /// Language toggle option for English, written in English in every locale.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language toggle option for Hindi, written in Hindi in every locale.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// Screen-reader label of the language toggle on Welcome.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get a11yLanguageToggle;

  /// Welcome screen (01) heading, both apps.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Proxy Care'**
  String get welcomeTitle;

  /// Welcome screen (01) subtitle in the User app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Hospital visits for your family, handled with care.'**
  String get welcomeUserSubtitle;

  /// Welcome screen (01) value proposition 1 in the User app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'A trained caretaker takes your family member to hospital and back.'**
  String get welcomeUserValueCompanion;

  /// Welcome screen (01) value proposition 2 in the User app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Follow the visit live, from pickup to drop-off.'**
  String get welcomeUserValueUpdates;

  /// Welcome screen (01) value proposition 3 in the User app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Pay securely for the visit and hospital services.'**
  String get welcomeUserValuePayments;

  /// Welcome screen (01) subtitle in the Caretaker app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Earn by helping patients reach their hospital visits.'**
  String get welcomeCaretakerSubtitle;

  /// Welcome screen (01) value proposition 1 in the Caretaker app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Earn for every hospital visit you complete.'**
  String get welcomeCaretakerValueEarn;

  /// Welcome screen (01) value proposition 2 in the Caretaker app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Go online when it suits you and accept visits near you.'**
  String get welcomeCaretakerValueFlexible;

  /// Welcome screen (01) value proposition 3 in the Caretaker app. Placeholder copy.
  ///
  /// In en, this message translates to:
  /// **'Get paid straight to your bank account.'**
  String get welcomeCaretakerValuePayouts;

  /// Welcome screen (01) primary button; opens Mobile number.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// Welcome screen (01) link that opens the Terms of Service.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get welcomeTermsLink;

  /// Welcome screen (01) link that opens the Privacy Policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get welcomePrivacyLink;

  /// Mobile number screen (02) app bar title.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberTitle;

  /// Mobile number screen (02) heading.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get mobileNumberHeading;

  /// Mobile number screen (02) text under the heading.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code by SMS to verify it.'**
  String get mobileNumberBody;

  /// Mobile number screen (02) label of the fixed +91 country code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get mobileNumberCountryCodeLabel;

  /// Mobile number screen (02) label of the 10-digit mobile field.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberFieldLabel;

  /// Mobile number screen (02) inline error for a number that is not a valid Indian mobile number.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get mobileNumberInvalid;

  /// Mobile number screen (02) primary button.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get mobileNumberSendOtp;

  /// Mobile number screen (02) error when the code could not be sent because the device is offline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get mobileNumberErrorNoInternet;

  /// Mobile number screen (02) error when the SMS service failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the code. Please try again.'**
  String get mobileNumberErrorSendFailed;

  /// Mobile number screen (02) error when the SMS service refused because of too many requests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get mobileNumberErrorRateLimited;

  /// Mobile number screen (02) note when the user was sent here because their session expired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get mobileNumberSessionExpired;

  /// Verify OTP screen (03) app bar title.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpTitle;

  /// Verify OTP screen (03) heading.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get verifyOtpHeading;

  /// Verify OTP screen (03) text naming the masked number the code went to.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone}'**
  String verifyOtpSentTo(String phone);

  /// Verify OTP screen (03) countdown until a new code can be requested.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String verifyOtpResendIn(String time);

  /// Verify OTP screen (03) action that sends a new code once the countdown ends.
  ///
  /// In en, this message translates to:
  /// **'Resend SMS'**
  String get verifyOtpResendSms;

  /// Verify OTP screen (03) action that returns to Mobile number.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get verifyOtpChangeNumber;

  /// Verify OTP screen (03) primary button.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyOtpVerify;

  /// Verify OTP screen (03) primary button label while the code is checked.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get verifyOtpVerifying;

  /// Verify OTP screen (03) inline error under the code cells for a wrong code.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Please try again.'**
  String get verifyOtpWrongCode;

  /// Verify OTP screen (03) error when the device is offline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get verifyOtpErrorNoInternet;

  /// Verify OTP screen (03) error when the sign-in service failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify the code. Please try again.'**
  String get verifyOtpErrorFailed;

  /// Verify OTP screen (03) error when Resend SMS failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send a new code. Please try again.'**
  String get verifyOtpErrorResendFailed;

  /// Verify OTP screen (03) error when the sign-in service refused because of too many requests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get verifyOtpErrorRateLimited;

  /// Verify OTP screen (03) confirmation after Resend SMS.
  ///
  /// In en, this message translates to:
  /// **'New code sent'**
  String get verifyOtpNewCodeSent;

  /// Shown after sign-in (and on launch) while the app finds where the person left off.
  ///
  /// In en, this message translates to:
  /// **'Setting up your account…'**
  String get sessionStartLoading;

  /// Title of the error shown when the account could not be loaded after sign-in.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your account'**
  String get sessionStartErrorTitle;

  /// Button that retries loading the account after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sessionStartRetry;

  /// Banner at the top of onboarding screens while the device has no connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Actions that need the internet won\'t work until you reconnect.'**
  String get onboardingOfflineBanner;

  /// Temporary body of onboarding and home screens that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'This screen is being built.'**
  String get onboardingPlaceholderBody;

  /// Temporary title of the User app home (B1).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get familyHomePlaceholderTitle;

  /// Temporary title of the Caretaker app home (P1).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get caretakerHomePlaceholderTitle;

  /// Sex option Female on User profile (04) and Add family member (05), and on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get familySexFemale;

  /// Sex option Male on User profile (04) and Add family member (05), and on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get familySexMale;

  /// Sex option Other on User profile (04) and Add family member (05), and on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get familySexOther;

  /// Inline error under a Full name field that is too short (04, 05).
  ///
  /// In en, this message translates to:
  /// **'Name must have at least {min} characters'**
  String familyNameTooShort(int min);

  /// Inline error under a Full name field that is too long (04, 05).
  ///
  /// In en, this message translates to:
  /// **'Name can have at most {max} characters'**
  String familyNameTooLong(int max);

  /// Inline error under a Full name field with digits or symbols (04, 05).
  ///
  /// In en, this message translates to:
  /// **'Name can only contain letters'**
  String get familyNameInvalid;

  /// Inline error under an Age field outside the allowed range (04, 05).
  ///
  /// In en, this message translates to:
  /// **'Enter an age between {min} and {max}'**
  String familyAgeOutOfRange(int min, int max);

  /// Error when saving on User profile (04) or Add family member (05) fails for lack of internet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get familyErrorNoInternet;

  /// App bar title of the User profile screen (04).
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get userProfileTitle;

  /// Heading of the User profile screen (04).
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get userProfileHeading;

  /// Body text under the heading of the User profile screen (04).
  ///
  /// In en, this message translates to:
  /// **'This helps us know who is booking and where you live.'**
  String get userProfileBody;

  /// Label of the Full name field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get userProfileNameLabel;

  /// Inline error under an empty Full name field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get userProfileNameMissing;

  /// Required label above the sex options on User profile (04); the asterisk marks it required.
  ///
  /// In en, this message translates to:
  /// **'Sex *'**
  String get userProfileSexLabel;

  /// Label of the optional Age field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get userProfileAgeLabel;

  /// Label of the read-only verified mobile field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get userProfileMobileLabel;

  /// Badge next to the verified mobile number on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get userProfileMobileVerified;

  /// Label of the Address field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get userProfileAddressLabel;

  /// Inline error under an empty Address field on User profile (04).
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get userProfileAddressMissing;

  /// Button that saves the User profile (04) and opens Add family member.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get userProfileContinue;

  /// Error when the saved User profile (04) cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile. Try again.'**
  String get userProfileLoadError;

  /// Button that reloads the User profile (04) after a load error.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get userProfileRetry;

  /// App bar title of the Add family member screen (05).
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get familyMemberAddTitle;

  /// App bar title of the Add family member screen (05) when editing a linked member.
  ///
  /// In en, this message translates to:
  /// **'Edit family member'**
  String get familyMemberEditTitle;

  /// Heading of the Add family member screen (05).
  ///
  /// In en, this message translates to:
  /// **'Who needs a caretaker?'**
  String get familyMemberHeading;

  /// Required label above the relation options on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Relation *'**
  String get familyMemberRelationLabel;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get familyRelationFather;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get familyRelationMother;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get familyRelationSpouse;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get familyRelationGrandparent;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get familyRelationSibling;

  /// Relation option and patient card text (05, 06).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get familyRelationOther;

  /// Inline error when no relation is chosen on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Choose how this person is related'**
  String get familyMemberRelationMissing;

  /// Label of the Full name field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get familyMemberNameLabel;

  /// Inline error under an empty Full name field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Enter their full name'**
  String get familyMemberNameMissing;

  /// Label of the required Age field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get familyMemberAgeLabel;

  /// Inline error under an empty Age field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Enter their age'**
  String get familyMemberAgeMissing;

  /// Required label above the sex options on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Sex *'**
  String get familyMemberSexLabel;

  /// Inline error when no sex is chosen on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Choose their sex'**
  String get familyMemberSexMissing;

  /// Label of the optional Mobile field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get familyMemberMobileLabel;

  /// Helper text under the Mobile field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'This number receives the pickup code when the caretaker arrives.'**
  String get familyMemberMobileHelper;

  /// Inline error under an invalid Mobile field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get familyMemberMobileInvalid;

  /// Label of the Address field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get familyMemberAddressLabel;

  /// Inline error under an empty Address field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Enter their address'**
  String get familyMemberAddressMissing;

  /// Required label above the mobility options on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'How do they move around? *'**
  String get familyMemberMobilityLabel;

  /// Mobility option (05) and mobility badge on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Walks on own'**
  String get familyMobilityAmbulatory;

  /// Mobility option (05) and mobility badge on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Wheelchair'**
  String get familyMobilityWheelchair;

  /// Mobility option (05) and mobility badge on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Bedridden'**
  String get familyMobilityBedridden;

  /// Inline error when no mobility option is chosen on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Choose how they move around'**
  String get familyMemberMobilityMissing;

  /// Label of the optional Health notes field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Health notes'**
  String get familyMemberHealthNotesLabel;

  /// Helper text under the Health notes field on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Anything the caretaker should know, such as diabetes or help on stairs.'**
  String get familyMemberHealthNotesHelper;

  /// Character counter under the Health notes field on Add family member (05), e.g. 120/500.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String familyMemberHealthNotesCounter(int count, int max);

  /// Button that saves the family member on Add family member (05).
  ///
  /// In en, this message translates to:
  /// **'Save family member'**
  String get familyMemberSave;

  /// Error when Add family member (05) cannot load the saved profile or the edited member.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this form. Try again.'**
  String get familyMemberLoadError;

  /// Button that reloads Add family member (05) after a load error.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get familyMemberRetry;

  /// App bar title of the Family linked screen (06).
  ///
  /// In en, this message translates to:
  /// **'Your family'**
  String get familyLinkedTitle;

  /// Heading of the Family linked screen (06).
  ///
  /// In en, this message translates to:
  /// **'Family linked'**
  String get familyLinkedHeading;

  /// Note on Family linked (06) that the User only pays when asked.
  ///
  /// In en, this message translates to:
  /// **'You only pay when we ask, for the services used on a visit.'**
  String get familyLinkedPayNote;

  /// Button on Family linked (06) that opens an empty Add family member form.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get familyLinkedAddAnother;

  /// Button on Family linked (06) that finishes onboarding and opens Home.
  ///
  /// In en, this message translates to:
  /// **'Book a caretaker'**
  String get familyLinkedBook;

  /// Error when the family list on Family linked (06) cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your family. Try again.'**
  String get familyLinkedLoadError;

  /// Button that reloads the family list on Family linked (06).
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get familyLinkedRetry;

  /// Details line on a patient card (06): relation, age in years, sex.
  ///
  /// In en, this message translates to:
  /// **'{relation} · {age} · {sex}'**
  String familyPatientDetails(String relation, int age, String sex);

  /// Screen-reader label of the edit button on a patient card (06).
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String a11yFamilyEditMember(String name);

  /// Screen-reader label of the loading placeholders on Family linked (06).
  ///
  /// In en, this message translates to:
  /// **'Loading your family'**
  String get a11yFamilyLoading;

  /// Retry button after a Caretaker app screen failed to load (C1, C2, C5, C6).
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get caretakerRetry;

  /// Error when a Caretaker app save fails because the device is offline (C2, C5).
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get caretakerErrorNoInternet;

  /// KYC progress caption, e.g. 'Step 2 of 4' (C1, C4).
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String caretakerStepProgress(int current, int total);

  /// KYC checklist step: the verified mobile number (C1).
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get caretakerStepMobileNumber;

  /// KYC checklist step: Basic information (C1).
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get caretakerStepBasicInformation;

  /// KYC checklist step: photo and video KYC call (C1).
  ///
  /// In en, this message translates to:
  /// **'Photo & video KYC'**
  String get caretakerStepPhotoKyc;

  /// KYC checklist step: payout bank account (C1).
  ///
  /// In en, this message translates to:
  /// **'Payout account'**
  String get caretakerStepPayoutAccount;

  /// Status badge of a finished KYC step (C1).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get caretakerStepDone;

  /// Status badge of the KYC step to do now (C1).
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get caretakerStepCurrent;

  /// Status badge of a locked KYC step (C1).
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get caretakerStepTodo;

  /// Title of the KYC checklist (C1).
  ///
  /// In en, this message translates to:
  /// **'KYC checklist'**
  String get caretakerChecklistTitle;

  /// Heading of the KYC checklist (C1).
  ///
  /// In en, this message translates to:
  /// **'Finish your KYC'**
  String get caretakerChecklistHeading;

  /// Intro text on the KYC checklist (C1).
  ///
  /// In en, this message translates to:
  /// **'Complete these steps so we can review your application. You can stop and continue any time.'**
  String get caretakerChecklistBody;

  /// Primary button on the KYC checklist that opens the current step (C1).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get caretakerChecklistContinue;

  /// Error when the KYC progress fails to load (C1).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your progress. Try again.'**
  String get caretakerChecklistLoadError;

  /// Title of Basic information (C2).
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get caretakerBasicInfoTitle;

  /// Heading of Basic information (C2).
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get caretakerBasicInfoHeading;

  /// Label of the Full name field (C2).
  ///
  /// In en, this message translates to:
  /// **'Full name (as on Aadhaar)'**
  String get caretakerBasicInfoNameLabel;

  /// Helper text under the Full name field (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter your name exactly as it appears on your Aadhaar'**
  String get caretakerBasicInfoNameHelper;

  /// Inline error when Full name is empty (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter your full name as on Aadhaar'**
  String get caretakerBasicInfoNameMissing;

  /// Label of the required sex options (C2).
  ///
  /// In en, this message translates to:
  /// **'Sex *'**
  String get caretakerBasicInfoSexLabel;

  /// Label of the Age field (C2).
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get caretakerBasicInfoAgeLabel;

  /// Inline error when Age is empty (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter your age'**
  String get caretakerBasicInfoAgeMissing;

  /// Inline error when Age is under 18 (C2).
  ///
  /// In en, this message translates to:
  /// **'You must be at least 18 to sign up'**
  String get caretakerBasicInfoAgeUnderage;

  /// Label of the Email field (C2).
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get caretakerBasicInfoEmailLabel;

  /// Inline error when Email is empty (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get caretakerBasicInfoEmailMissing;

  /// Inline error for an invalid email (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get caretakerBasicInfoEmailInvalid;

  /// Inline error when another caretaker already uses the email (C2).
  ///
  /// In en, this message translates to:
  /// **'This email is already in use'**
  String get caretakerBasicInfoEmailInUse;

  /// Label of the read-only contact number, the signed-in mobile (C2).
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get caretakerBasicInfoContactLabel;

  /// Label of the Residential address field (C2).
  ///
  /// In en, this message translates to:
  /// **'Residential address'**
  String get caretakerBasicInfoAddressLabel;

  /// Inline error when Residential address is empty (C2).
  ///
  /// In en, this message translates to:
  /// **'Enter your residential address'**
  String get caretakerBasicInfoAddressMissing;

  /// Label of the optional Occupation field (C2).
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get caretakerBasicInfoOccupationLabel;

  /// Label of the optional marital status options (C2).
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get caretakerBasicInfoMaritalLabel;

  /// Marital status option Single (C2).
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get caretakerMaritalSingle;

  /// Marital status option Married (C2).
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get caretakerMaritalMarried;

  /// Primary button on Basic information (C2).
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get caretakerBasicInfoSave;

  /// Caption under the disabled Save and continue button (C2).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 required field left} other{{count} required fields left}}'**
  String caretakerBasicInfoFieldsLeft(int count);

  /// Error when the saved basic information fails to load (C2).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your details. Try again.'**
  String get caretakerBasicInfoLoadError;

  /// Title of Photo & identity check (C4).
  ///
  /// In en, this message translates to:
  /// **'Photo & identity check'**
  String get caretakerPhotoTitle;

  /// Heading of the photo section (C4).
  ///
  /// In en, this message translates to:
  /// **'Your profile photo'**
  String get caretakerPhotoHeading;

  /// Photo guidance for an upper-body portrait (C4).
  ///
  /// In en, this message translates to:
  /// **'Take an upper-body photo facing the camera, in good light, with nothing covering your face.'**
  String get caretakerPhotoGuidance;

  /// Button that opens the camera (C4).
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get caretakerPhotoTake;

  /// Button on the camera screen that discards a captured photo and shows the live camera again (C4).
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get caretakerPhotoRetake;

  /// Button on the camera screen that confirms a captured photo (C4).
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get caretakerPhotoUse;

  /// Button on the camera screen that closes the camera without a photo (C4).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get caretakerPhotoCancel;

  /// Button that replaces a confirmed photo (C4).
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get caretakerPhotoReplace;

  /// Message when camera permission is denied (C4).
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to take your photo'**
  String get caretakerPhotoPermissionDenied;

  /// Action that opens the app's system settings (C4).
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get caretakerPhotoOpenSettings;

  /// Message when the device has no camera or the camera could not be opened (C4).
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t be opened. Check that this device has a camera and no other app is using it.'**
  String get caretakerPhotoCameraUnavailable;

  /// Error when the profile photo upload fails (C4).
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed. Please try again.'**
  String get caretakerPhotoUploadFailed;

  /// Progress text while the photo uploads and the call is booked (C4).
  ///
  /// In en, this message translates to:
  /// **'Uploading your photo…'**
  String get caretakerPhotoUploading;

  /// Heading of the video KYC call section (C4).
  ///
  /// In en, this message translates to:
  /// **'Video KYC call'**
  String get caretakerCallHeading;

  /// Intro text of the video KYC call section (C4).
  ///
  /// In en, this message translates to:
  /// **'Pick a time for a short video call to confirm your identity.'**
  String get caretakerCallBody;

  /// Label of the video KYC call time field (C4).
  ///
  /// In en, this message translates to:
  /// **'Call time'**
  String get caretakerCallTimeLabel;

  /// Button and empty value of the video KYC call time (C4).
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get caretakerCallChoose;

  /// Button that changes the chosen video KYC call time (C4).
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get caretakerCallChange;

  /// Inline error when the chosen call time has passed (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future'**
  String get caretakerCallTimeInPast;

  /// Primary button that uploads the photo and books the call (C4).
  ///
  /// In en, this message translates to:
  /// **'Book call'**
  String get caretakerPhotoBook;

  /// Caption under the disabled Book call button (C4).
  ///
  /// In en, this message translates to:
  /// **'Take your photo and choose a time for your video call'**
  String get caretakerPhotoMissingBoth;

  /// Caption under the disabled Book call button when only the photo is missing (C4).
  ///
  /// In en, this message translates to:
  /// **'Take your photo'**
  String get caretakerPhotoMissingPhoto;

  /// Caption under the disabled Book call button when only the call time is missing (C4).
  ///
  /// In en, this message translates to:
  /// **'Choose a time for your video call'**
  String get caretakerPhotoMissingTime;

  /// Title of the video KYC time picker sheet (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Choose a call time'**
  String get caretakerPickerTitle;

  /// Note in the time picker that times are IST (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Times are in India time (IST).'**
  String get caretakerPickerZoneNote;

  /// Button that confirms the picked call time (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Confirm time'**
  String get caretakerPickerConfirm;

  /// Relative day of a call time (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get caretakerDayToday;

  /// Relative day of a call time (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get caretakerDayTomorrow;

  /// Relative day of a call time (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'Day after tomorrow'**
  String get caretakerDayAfterTomorrow;

  /// A call time, e.g. 'Tomorrow, 11:00 AM' (C4, C6).
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String caretakerCallAt(String day, String time);

  /// Title of Payout account (C5).
  ///
  /// In en, this message translates to:
  /// **'Payout account'**
  String get caretakerPayoutTitle;

  /// Heading of Payout account (C5).
  ///
  /// In en, this message translates to:
  /// **'Where should we pay you?'**
  String get caretakerPayoutHeading;

  /// Label of the Account holder name field (C5).
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get caretakerPayoutHolderLabel;

  /// Inline error when Account holder name is empty (C5).
  ///
  /// In en, this message translates to:
  /// **'Enter the account holder\'s name'**
  String get caretakerPayoutHolderMissing;

  /// Label of the Account number field (C5).
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get caretakerPayoutAccountLabel;

  /// Inline error when Account number is empty (C5).
  ///
  /// In en, this message translates to:
  /// **'Enter your account number'**
  String get caretakerPayoutAccountMissing;

  /// Inline error for an invalid account number (C5).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid account number (9 to 18 digits)'**
  String get caretakerPayoutAccountInvalid;

  /// Label of the Re-enter account number field (C5).
  ///
  /// In en, this message translates to:
  /// **'Re-enter account number'**
  String get caretakerPayoutConfirmLabel;

  /// Inline error when Re-enter account number is empty (C5).
  ///
  /// In en, this message translates to:
  /// **'Re-enter your account number'**
  String get caretakerPayoutConfirmMissing;

  /// Inline error when the two account numbers differ (C5).
  ///
  /// In en, this message translates to:
  /// **'Account numbers don\'t match'**
  String get caretakerPayoutConfirmMismatch;

  /// Label of the IFSC field (C5).
  ///
  /// In en, this message translates to:
  /// **'IFSC'**
  String get caretakerPayoutIfscLabel;

  /// Inline error when IFSC is empty (C5).
  ///
  /// In en, this message translates to:
  /// **'Enter the IFSC'**
  String get caretakerPayoutIfscMissing;

  /// Inline error for a badly formed IFSC (C5).
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 11-character IFSC'**
  String get caretakerPayoutIfscInvalid;

  /// Inline error when no bank branch has the IFSC (C5).
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this IFSC'**
  String get caretakerPayoutIfscNotFound;

  /// Inline error when the IFSC lookup fails for another reason (C5).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check this IFSC. Try again.'**
  String get caretakerPayoutIfscLookupFailed;

  /// Label of the read-only Bank field (C5).
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get caretakerPayoutBankLabel;

  /// Label of the read-only Branch field (C5).
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get caretakerPayoutBranchLabel;

  /// Note that a ₹1 test deposit confirms the account (C5).
  ///
  /// In en, this message translates to:
  /// **'We\'ll send ₹1 to this account to confirm it.'**
  String get caretakerPayoutDepositNote;

  /// Primary button on Payout account (C5).
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get caretakerPayoutSubmit;

  /// Error when the saved bank details fail to load (C5).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your bank details. Try again.'**
  String get caretakerPayoutLoadError;

  /// Title of Under review (C6).
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get caretakerReviewTitle;

  /// Heading of Under review (C6).
  ///
  /// In en, this message translates to:
  /// **'Your application is under review'**
  String get caretakerReviewHeading;

  /// Intro text of Under review (C6).
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know as soon as you\'re approved.'**
  String get caretakerReviewBody;

  /// Heading of Under review when the application was rejected (C6).
  ///
  /// In en, this message translates to:
  /// **'Your application was not approved'**
  String get caretakerReviewRejectedHeading;

  /// The admin's rejection reason (C6).
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String caretakerReviewRejectedReason(String reason);

  /// Timeline entry: details submitted (C6).
  ///
  /// In en, this message translates to:
  /// **'Details submitted'**
  String get caretakerReviewDetailsSubmitted;

  /// Timeline entry: the ₹1 bank check (C6).
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get caretakerReviewBank;

  /// Timeline entry: the video KYC call (C6).
  ///
  /// In en, this message translates to:
  /// **'Video KYC call'**
  String get caretakerReviewCall;

  /// Timeline entry: approval (C6).
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get caretakerReviewApproval;

  /// Timeline state: finished (C6).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get caretakerReviewStateDone;

  /// Timeline state: the bank check is pending (C6).
  ///
  /// In en, this message translates to:
  /// **'Confirming'**
  String get caretakerReviewStateConfirming;

  /// Timeline state: the video call is booked (C6).
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get caretakerReviewStateUpcoming;

  /// Timeline state: not started (C6).
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get caretakerReviewStateToDo;

  /// Timeline state: the bank check failed (C6).
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get caretakerReviewStateFailed;

  /// Timeline state: the video KYC was rejected (C6).
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get caretakerReviewStateNotApproved;

  /// Timeline state: approval is in progress (C6).
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get caretakerReviewStateInProgress;

  /// Bank entry body while the ₹1 test deposit is pending (C6).
  ///
  /// In en, this message translates to:
  /// **'Confirming your account'**
  String get caretakerReviewBankConfirming;

  /// Bank entry body when the account is confirmed (C6).
  ///
  /// In en, this message translates to:
  /// **'Account confirmed'**
  String get caretakerReviewBankConfirmed;

  /// Bank entry error when the ₹1 deposit failed (C6).
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send ₹1 to this account. Check the details and try again.'**
  String get caretakerReviewBankDepositFailed;

  /// Bank entry error when the bank's holder name differs (C6).
  ///
  /// In en, this message translates to:
  /// **'The account holder name doesn\'t match the bank\'s records'**
  String get caretakerReviewBankNameMismatch;

  /// Bank entry error when the bank returned no name to compare, or another failure (C6).
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this account. Check the details and try again.'**
  String get caretakerReviewBankUnconfirmed;

  /// Action that opens Payout account after a failed bank check (C6).
  ///
  /// In en, this message translates to:
  /// **'Update bank details'**
  String get caretakerReviewUpdateBank;

  /// Video entry body when no call time is known (C6).
  ///
  /// In en, this message translates to:
  /// **'No call booked'**
  String get caretakerReviewCallNotBooked;

  /// Approval entry body (C6).
  ///
  /// In en, this message translates to:
  /// **'Usually about 24 hours after your call'**
  String get caretakerReviewApprovalBody;

  /// Approval entry body when the video is approved but the bank is not confirmed (C6).
  ///
  /// In en, this message translates to:
  /// **'Waiting for your bank account to be confirmed'**
  String get caretakerReviewApprovalWaitingBank;

  /// Action that opens the time picker to move the call (C6).
  ///
  /// In en, this message translates to:
  /// **'Reschedule call'**
  String get caretakerReviewReschedule;

  /// Snackbar after the call is rescheduled (C6).
  ///
  /// In en, this message translates to:
  /// **'Call time updated'**
  String get caretakerReviewRescheduled;

  /// Button that opens Home (C6).
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get caretakerReviewGoHome;

  /// Error when the review status fails to load (C6).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your status. Try again.'**
  String get caretakerReviewLoadError;

  /// Screen-reader label of the KYC checklist placeholders (C1).
  ///
  /// In en, this message translates to:
  /// **'Loading your progress'**
  String get a11yCaretakerChecklistLoading;

  /// Screen-reader label of the empty portrait frame (C4).
  ///
  /// In en, this message translates to:
  /// **'No photo yet'**
  String get a11yCaretakerPhotoEmpty;

  /// Screen-reader label of the portrait frame with a photo (C4).
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get a11yCaretakerPhotoTaken;

  /// Screen-reader label of the IFSC lookup indicator (C5).
  ///
  /// In en, this message translates to:
  /// **'Looking up the IFSC'**
  String get a11yCaretakerIfscLookup;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

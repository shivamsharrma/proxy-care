// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get errorNetwork => 'कनेक्ट नहीं हो सका। कृपया अपना इंटरनेट कनेक्शन जाँचें।';

  @override
  String get errorTimeout => 'अनुरोध में बहुत समय लगा। कृपया फिर कोशिश करें।';

  @override
  String get errorUnauthenticated => 'आपका सत्र समाप्त हो गया है। कृपया फिर से साइन इन करें।';

  @override
  String get errorForbidden => 'आपको यह काम करने की अनुमति नहीं है।';

  @override
  String get errorNotFound => 'माँगी गई जानकारी नहीं मिली।';

  @override
  String get errorValidation => 'कृपया डाली गई जानकारी जाँचें।';

  @override
  String get errorConflict => 'यह जानकारी बदल गई है। कृपया रीफ़्रेश करके फिर कोशिश करें।';

  @override
  String get errorBusinessRule => 'यह काम अभी पूरा नहीं किया जा सकता।';

  @override
  String get errorRateLimited => 'बहुत ज़्यादा अनुरोध। कृपया बाद में फिर कोशिश करें।';

  @override
  String get errorServer => 'हमारी ओर से कुछ गलत हो गया। कृपया बाद में फिर कोशिश करें।';

  @override
  String get errorServiceUnavailable => 'सेवा कुछ समय के लिए उपलब्ध नहीं है। कृपया फिर कोशिश करें।';

  @override
  String get errorUnknown => 'कुछ गलत हो गया। कृपया फिर कोशिश करें।';

  @override
  String get a11yBack => 'वापस';

  @override
  String get a11yClose => 'बंद करें';

  @override
  String get a11yOtpField => 'वन-टाइम कोड';

  @override
  String a11yOtpDigit(int position, int length) {
    return '$length में से अंक $position';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '1 घंटा',
    );
    return '$_temp0';
  }

  @override
  String a11yStepProgress(int current, int total) {
    return '$total में से चरण $current';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get a11yLanguageToggle => 'ऐप की भाषा';

  @override
  String get welcomeTitle => 'प्रॉक्सी केयर में आपका स्वागत है';

  @override
  String get welcomeUserSubtitle => 'आपके परिवार के अस्पताल के दौरे, पूरी देखभाल के साथ।';

  @override
  String get welcomeUserValueCompanion => 'एक प्रशिक्षित केयरटेकर आपके परिवार के सदस्य को अस्पताल ले जाता है और वापस लाता है।';

  @override
  String get welcomeUserValueUpdates => 'पिकअप से वापसी तक, दौरे की लाइव जानकारी पाएँ।';

  @override
  String get welcomeUserValuePayments => 'दौरे और अस्पताल सेवाओं का सुरक्षित भुगतान करें।';

  @override
  String get welcomeCaretakerSubtitle => 'मरीज़ों को उनके अस्पताल के दौरे तक पहुँचाकर कमाई करें।';

  @override
  String get welcomeCaretakerValueEarn => 'हर पूरे किए गए अस्पताल दौरे के लिए कमाई करें।';

  @override
  String get welcomeCaretakerValueFlexible => 'अपनी सुविधा से ऑनलाइन हों और पास के दौरे स्वीकार करें।';

  @override
  String get welcomeCaretakerValuePayouts => 'भुगतान सीधे अपने बैंक खाते में पाएँ।';

  @override
  String get welcomeGetStarted => 'शुरू करें';

  @override
  String get welcomeTermsLink => 'नियम';

  @override
  String get welcomePrivacyLink => 'गोपनीयता';

  @override
  String get mobileNumberTitle => 'मोबाइल नंबर';

  @override
  String get mobileNumberHeading => 'अपना मोबाइल नंबर डालें';

  @override
  String get mobileNumberBody => 'पुष्टि के लिए हम SMS से 6 अंकों का कोड भेजेंगे।';

  @override
  String get mobileNumberCountryCodeLabel => 'कोड';

  @override
  String get mobileNumberFieldLabel => 'मोबाइल नंबर';

  @override
  String get mobileNumberInvalid => 'मान्य 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get mobileNumberSendOtp => 'OTP भेजें';

  @override
  String get mobileNumberErrorNoInternet => 'इंटरनेट कनेक्शन नहीं है। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get mobileNumberErrorSendFailed => 'कोड नहीं भेजा जा सका। कृपया फिर कोशिश करें।';

  @override
  String get mobileNumberErrorRateLimited => 'बहुत ज़्यादा कोशिशें। कुछ मिनट बाद फिर कोशिश करें।';

  @override
  String get mobileNumberSessionExpired => 'आपका सत्र समाप्त हो गया है। कृपया फिर से साइन इन करें।';

  @override
  String get verifyOtpTitle => 'OTP सत्यापित करें';

  @override
  String get verifyOtpHeading => '6 अंकों का कोड डालें';

  @override
  String verifyOtpSentTo(String phone) {
    return 'हमने $phone पर कोड भेजा है';
  }

  @override
  String verifyOtpResendIn(String time) {
    return '$time में कोड फिर भेजें';
  }

  @override
  String get verifyOtpResendSms => 'SMS फिर भेजें';

  @override
  String get verifyOtpChangeNumber => 'नंबर बदलें';

  @override
  String get verifyOtpVerify => 'सत्यापित करें';

  @override
  String get verifyOtpVerifying => 'सत्यापित हो रहा है';

  @override
  String get verifyOtpWrongCode => 'यह कोड गलत है। कृपया फिर कोशिश करें।';

  @override
  String get verifyOtpErrorNoInternet => 'इंटरनेट कनेक्शन नहीं है। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get verifyOtpErrorFailed => 'कोड सत्यापित नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get verifyOtpErrorResendFailed => 'नया कोड नहीं भेजा जा सका। कृपया फिर कोशिश करें।';

  @override
  String get verifyOtpErrorRateLimited => 'बहुत ज़्यादा कोशिशें। कुछ मिनट बाद फिर कोशिश करें।';

  @override
  String get verifyOtpNewCodeSent => 'नया कोड भेज दिया गया';

  @override
  String get sessionStartLoading => 'आपका खाता तैयार हो रहा है…';

  @override
  String get sessionStartErrorTitle => 'हम आपका खाता लोड नहीं कर सके';

  @override
  String get sessionStartRetry => 'फिर कोशिश करें';

  @override
  String get onboardingOfflineBanner => 'आप ऑफ़लाइन हैं। इंटरनेट वाले काम दोबारा कनेक्ट होने तक नहीं होंगे।';

  @override
  String get onboardingPlaceholderBody => 'यह स्क्रीन अभी बनाई जा रही है।';

  @override
  String get familyHomePlaceholderTitle => 'होम';

  @override
  String get caretakerHomePlaceholderTitle => 'होम';

  @override
  String get familySexFemale => 'महिला';

  @override
  String get familySexMale => 'पुरुष';

  @override
  String get familySexOther => 'अन्य';

  @override
  String familyNameTooShort(int min) {
    return 'नाम में कम से कम $min अक्षर होने चाहिए';
  }

  @override
  String familyNameTooLong(int max) {
    return 'नाम में ज़्यादा से ज़्यादा $max अक्षर हो सकते हैं';
  }

  @override
  String get familyNameInvalid => 'नाम में केवल अक्षर हो सकते हैं';

  @override
  String familyAgeOutOfRange(int min, int max) {
    return '$min से $max के बीच की उम्र डालें';
  }

  @override
  String get familyErrorNoInternet => 'इंटरनेट कनेक्शन नहीं है। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get userProfileTitle => 'आपकी प्रोफ़ाइल';

  @override
  String get userProfileHeading => 'अपने बारे में बताएँ';

  @override
  String get userProfileBody => 'इससे हमें पता चलता है कि बुकिंग कौन कर रहा है और आप कहाँ रहते हैं।';

  @override
  String get userProfileNameLabel => 'पूरा नाम';

  @override
  String get userProfileNameMissing => 'अपना पूरा नाम डालें';

  @override
  String get userProfileSexLabel => 'लिंग *';

  @override
  String get userProfileAgeLabel => 'उम्र';

  @override
  String get userProfileMobileLabel => 'मोबाइल नंबर';

  @override
  String get userProfileMobileVerified => 'सत्यापित';

  @override
  String get userProfileAddressLabel => 'पता';

  @override
  String get userProfileAddressMissing => 'अपना पता डालें';

  @override
  String get userProfileContinue => 'आगे बढ़ें';

  @override
  String get userProfileLoadError => 'आपकी प्रोफ़ाइल लोड नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get userProfileRetry => 'फिर कोशिश करें';

  @override
  String get familyMemberAddTitle => 'परिवार का सदस्य जोड़ें';

  @override
  String get familyMemberEditTitle => 'परिवार के सदस्य की जानकारी बदलें';

  @override
  String get familyMemberHeading => 'किसे केयरटेकर की ज़रूरत है?';

  @override
  String get familyMemberRelationLabel => 'रिश्ता *';

  @override
  String get familyRelationFather => 'पिता';

  @override
  String get familyRelationMother => 'माता';

  @override
  String get familyRelationSpouse => 'पति/पत्नी';

  @override
  String get familyRelationGrandparent => 'दादा-दादी/नाना-नानी';

  @override
  String get familyRelationSibling => 'भाई/बहन';

  @override
  String get familyRelationOther => 'अन्य';

  @override
  String get familyMemberRelationMissing => 'चुनें कि यह व्यक्ति आपका क्या लगता है';

  @override
  String get familyMemberNameLabel => 'पूरा नाम';

  @override
  String get familyMemberNameMissing => 'उनका पूरा नाम डालें';

  @override
  String get familyMemberAgeLabel => 'उम्र';

  @override
  String get familyMemberAgeMissing => 'उनकी उम्र डालें';

  @override
  String get familyMemberSexLabel => 'लिंग *';

  @override
  String get familyMemberSexMissing => 'उनका लिंग चुनें';

  @override
  String get familyMemberMobileLabel => 'मोबाइल';

  @override
  String get familyMemberMobileHelper => 'केयरटेकर के पहुँचने पर इस नंबर पर पिकअप कोड आता है।';

  @override
  String get familyMemberMobileInvalid => 'सही 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get familyMemberAddressLabel => 'पता';

  @override
  String get familyMemberAddressMissing => 'उनका पता डालें';

  @override
  String get familyMemberMobilityLabel => 'वे कैसे चलते-फिरते हैं? *';

  @override
  String get familyMobilityAmbulatory => 'खुद चलते हैं';

  @override
  String get familyMobilityWheelchair => 'व्हीलचेयर';

  @override
  String get familyMobilityBedridden => 'बिस्तर पर';

  @override
  String get familyMemberMobilityMissing => 'चुनें कि वे कैसे चलते-फिरते हैं';

  @override
  String get familyMemberHealthNotesLabel => 'स्वास्थ्य संबंधी जानकारी';

  @override
  String get familyMemberHealthNotesHelper => 'केयरटेकर को जो पता होना चाहिए, जैसे डायबिटीज़ या सीढ़ियों पर मदद।';

  @override
  String familyMemberHealthNotesCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get familyMemberSave => 'परिवार का सदस्य सहेजें';

  @override
  String get familyMemberLoadError => 'यह फ़ॉर्म लोड नहीं हो सका। फिर कोशिश करें।';

  @override
  String get familyMemberRetry => 'फिर कोशिश करें';

  @override
  String get familyLinkedTitle => 'आपका परिवार';

  @override
  String get familyLinkedHeading => 'परिवार जुड़ गया';

  @override
  String get familyLinkedPayNote => 'आप सिर्फ़ तब भुगतान करते हैं जब हम माँगें, विज़िट में ली गई सेवाओं के लिए।';

  @override
  String get familyLinkedAddAnother => 'एक और जोड़ें';

  @override
  String get familyLinkedBook => 'केयरटेकर बुक करें';

  @override
  String get familyLinkedLoadError => 'आपका परिवार लोड नहीं हो सका। फिर कोशिश करें।';

  @override
  String get familyLinkedRetry => 'फिर कोशिश करें';

  @override
  String familyPatientDetails(String relation, int age, String sex) {
    return '$relation · $age · $sex';
  }

  @override
  String a11yFamilyEditMember(String name) {
    return '$name की जानकारी बदलें';
  }

  @override
  String get a11yFamilyLoading => 'आपका परिवार लोड हो रहा है';

  @override
  String get caretakerRetry => 'फिर कोशिश करें';

  @override
  String get caretakerErrorNoInternet => 'इंटरनेट कनेक्शन नहीं है। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String caretakerStepProgress(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get caretakerStepMobileNumber => 'मोबाइल नंबर';

  @override
  String get caretakerStepBasicInformation => 'बुनियादी जानकारी';

  @override
  String get caretakerStepPhotoKyc => 'फ़ोटो और वीडियो KYC';

  @override
  String get caretakerStepPayoutAccount => 'भुगतान खाता';

  @override
  String get caretakerStepDone => 'पूरा';

  @override
  String get caretakerStepCurrent => 'मौजूदा';

  @override
  String get caretakerStepTodo => 'बाकी';

  @override
  String get caretakerChecklistTitle => 'KYC चेकलिस्ट';

  @override
  String get caretakerChecklistHeading => 'अपना KYC पूरा करें';

  @override
  String get caretakerChecklistBody => 'ये चरण पूरे करें ताकि हम आपके आवेदन की समीक्षा कर सकें। आप कभी भी रुककर बाद में जारी रख सकते हैं।';

  @override
  String get caretakerChecklistContinue => 'जारी रखें';

  @override
  String get caretakerChecklistLoadError => 'आपकी प्रगति लोड नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get caretakerBasicInfoTitle => 'बुनियादी जानकारी';

  @override
  String get caretakerBasicInfoHeading => 'अपने बारे में बताएँ';

  @override
  String get caretakerBasicInfoNameLabel => 'पूरा नाम (आधार के अनुसार)';

  @override
  String get caretakerBasicInfoNameHelper => 'अपना नाम ठीक वैसे ही लिखें जैसा आपके आधार पर है';

  @override
  String get caretakerBasicInfoNameMissing => 'आधार के अनुसार अपना पूरा नाम डालें';

  @override
  String get caretakerBasicInfoSexLabel => 'लिंग *';

  @override
  String get caretakerBasicInfoAgeLabel => 'उम्र';

  @override
  String get caretakerBasicInfoAgeMissing => 'अपनी उम्र डालें';

  @override
  String get caretakerBasicInfoAgeUnderage => 'साइन अप करने के लिए आपकी उम्र कम से कम 18 होनी चाहिए';

  @override
  String get caretakerBasicInfoEmailLabel => 'ईमेल';

  @override
  String get caretakerBasicInfoEmailMissing => 'अपना ईमेल पता डालें';

  @override
  String get caretakerBasicInfoEmailInvalid => 'सही ईमेल पता डालें';

  @override
  String get caretakerBasicInfoEmailInUse => 'यह ईमेल पहले से इस्तेमाल में है';

  @override
  String get caretakerBasicInfoContactLabel => 'संपर्क नंबर';

  @override
  String get caretakerBasicInfoAddressLabel => 'घर का पता';

  @override
  String get caretakerBasicInfoAddressMissing => 'अपने घर का पता डालें';

  @override
  String get caretakerBasicInfoOccupationLabel => 'पेशा';

  @override
  String get caretakerBasicInfoMaritalLabel => 'वैवाहिक स्थिति';

  @override
  String get caretakerMaritalSingle => 'अविवाहित';

  @override
  String get caretakerMaritalMarried => 'विवाहित';

  @override
  String get caretakerBasicInfoSave => 'सेव करें और जारी रखें';

  @override
  String caretakerBasicInfoFieldsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ज़रूरी जानकारियाँ बाकी हैं',
      one: '1 ज़रूरी जानकारी बाकी है',
    );
    return '$_temp0';
  }

  @override
  String get caretakerBasicInfoLoadError => 'आपकी जानकारी लोड नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get caretakerPhotoTitle => 'फ़ोटो और पहचान जाँच';

  @override
  String get caretakerPhotoHeading => 'आपकी प्रोफ़ाइल फ़ोटो';

  @override
  String get caretakerPhotoGuidance => 'अच्छी रोशनी में कैमरे की ओर देखते हुए कमर से ऊपर की फ़ोटो लें, चेहरा ढका न हो।';

  @override
  String get caretakerPhotoTake => 'फ़ोटो लें';

  @override
  String get caretakerPhotoRetake => 'दोबारा लें';

  @override
  String get caretakerPhotoUse => 'यह फ़ोटो इस्तेमाल करें';

  @override
  String get caretakerPhotoCancel => 'रद्द करें';

  @override
  String get caretakerPhotoReplace => 'फ़ोटो दोबारा लें';

  @override
  String get caretakerPhotoPermissionDenied => 'अपनी फ़ोटो लेने के लिए कैमरा इस्तेमाल करने की अनुमति दें';

  @override
  String get caretakerPhotoOpenSettings => 'सेटिंग खोलें';

  @override
  String get caretakerPhotoCameraUnavailable => 'कैमरा नहीं खुल सका। जाँचें कि इस डिवाइस में कैमरा है और कोई दूसरा ऐप उसे इस्तेमाल नहीं कर रहा है।';

  @override
  String get caretakerPhotoUploadFailed => 'फ़ोटो अपलोड नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get caretakerPhotoUploading => 'आपकी फ़ोटो अपलोड हो रही है…';

  @override
  String get caretakerCallHeading => 'वीडियो KYC कॉल';

  @override
  String get caretakerCallBody => 'अपनी पहचान की पुष्टि के लिए छोटी वीडियो कॉल का समय चुनें।';

  @override
  String get caretakerCallTimeLabel => 'कॉल का समय';

  @override
  String get caretakerCallChoose => 'समय चुनें';

  @override
  String get caretakerCallChange => 'समय बदलें';

  @override
  String get caretakerCallTimeInPast => 'आगे का कोई समय चुनें';

  @override
  String get caretakerPhotoBook => 'कॉल बुक करें';

  @override
  String get caretakerPhotoMissingBoth => 'अपनी फ़ोटो लें और वीडियो कॉल का समय चुनें';

  @override
  String get caretakerPhotoMissingPhoto => 'अपनी फ़ोटो लें';

  @override
  String get caretakerPhotoMissingTime => 'अपनी वीडियो कॉल का समय चुनें';

  @override
  String get caretakerPickerTitle => 'कॉल का समय चुनें';

  @override
  String get caretakerPickerZoneNote => 'समय भारतीय समय (IST) में हैं।';

  @override
  String get caretakerPickerConfirm => 'समय पक्का करें';

  @override
  String get caretakerDayToday => 'आज';

  @override
  String get caretakerDayTomorrow => 'कल';

  @override
  String get caretakerDayAfterTomorrow => 'परसों';

  @override
  String caretakerCallAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get caretakerPayoutTitle => 'भुगतान खाता';

  @override
  String get caretakerPayoutHeading => 'हम आपको किस खाते में भुगतान करें?';

  @override
  String get caretakerPayoutHolderLabel => 'खाताधारक का नाम';

  @override
  String get caretakerPayoutHolderMissing => 'खाताधारक का नाम डालें';

  @override
  String get caretakerPayoutAccountLabel => 'खाता संख्या';

  @override
  String get caretakerPayoutAccountMissing => 'अपनी खाता संख्या डालें';

  @override
  String get caretakerPayoutAccountInvalid => 'सही खाता संख्या डालें (9 से 18 अंक)';

  @override
  String get caretakerPayoutConfirmLabel => 'खाता संख्या दोबारा डालें';

  @override
  String get caretakerPayoutConfirmMissing => 'अपनी खाता संख्या दोबारा डालें';

  @override
  String get caretakerPayoutConfirmMismatch => 'खाता संख्याएँ मेल नहीं खातीं';

  @override
  String get caretakerPayoutIfscLabel => 'IFSC';

  @override
  String get caretakerPayoutIfscMissing => 'IFSC डालें';

  @override
  String get caretakerPayoutIfscInvalid => 'सही 11 अक्षरों का IFSC डालें';

  @override
  String get caretakerPayoutIfscNotFound => 'यह IFSC नहीं मिला';

  @override
  String get caretakerPayoutIfscLookupFailed => 'यह IFSC जाँचा नहीं जा सका। फिर कोशिश करें।';

  @override
  String get caretakerPayoutBankLabel => 'बैंक';

  @override
  String get caretakerPayoutBranchLabel => 'शाखा';

  @override
  String get caretakerPayoutDepositNote => 'खाते की पुष्टि के लिए हम इसमें ₹1 भेजेंगे।';

  @override
  String get caretakerPayoutSubmit => 'समीक्षा के लिए भेजें';

  @override
  String get caretakerPayoutLoadError => 'आपके बैंक विवरण लोड नहीं हो सके। फिर कोशिश करें।';

  @override
  String get caretakerReviewTitle => 'समीक्षा में';

  @override
  String get caretakerReviewHeading => 'आपके आवेदन की समीक्षा हो रही है';

  @override
  String get caretakerReviewBody => 'मंज़ूरी मिलते ही हम आपको बताएँगे।';

  @override
  String get caretakerReviewRejectedHeading => 'आपका आवेदन मंज़ूर नहीं हुआ';

  @override
  String caretakerReviewRejectedReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get caretakerReviewDetailsSubmitted => 'जानकारी भेज दी गई';

  @override
  String get caretakerReviewBank => 'बैंक खाता';

  @override
  String get caretakerReviewCall => 'वीडियो KYC कॉल';

  @override
  String get caretakerReviewApproval => 'मंज़ूरी';

  @override
  String get caretakerReviewStateDone => 'पूरा';

  @override
  String get caretakerReviewStateConfirming => 'पुष्टि हो रही है';

  @override
  String get caretakerReviewStateUpcoming => 'आने वाली';

  @override
  String get caretakerReviewStateToDo => 'बाकी';

  @override
  String get caretakerReviewStateFailed => 'असफल';

  @override
  String get caretakerReviewStateNotApproved => 'मंज़ूर नहीं';

  @override
  String get caretakerReviewStateInProgress => 'जारी है';

  @override
  String get caretakerReviewBankConfirming => 'आपके खाते की पुष्टि हो रही है';

  @override
  String get caretakerReviewBankConfirmed => 'खाते की पुष्टि हो गई';

  @override
  String get caretakerReviewBankDepositFailed => 'हम इस खाते में ₹1 नहीं भेज सके। विवरण जाँचें और फिर कोशिश करें।';

  @override
  String get caretakerReviewBankNameMismatch => 'खाताधारक का नाम बैंक के रिकॉर्ड से मेल नहीं खाता';

  @override
  String get caretakerReviewBankUnconfirmed => 'हम इस खाते की पुष्टि नहीं कर सके। विवरण जाँचें और फिर कोशिश करें।';

  @override
  String get caretakerReviewUpdateBank => 'बैंक विवरण बदलें';

  @override
  String get caretakerReviewCallNotBooked => 'कोई कॉल बुक नहीं है';

  @override
  String get caretakerReviewApprovalBody => 'आम तौर पर आपकी कॉल के लगभग 24 घंटे बाद';

  @override
  String get caretakerReviewApprovalWaitingBank => 'आपके बैंक खाते की पुष्टि का इंतज़ार है';

  @override
  String get caretakerReviewReschedule => 'कॉल का समय बदलें';

  @override
  String get caretakerReviewRescheduled => 'कॉल का समय बदल दिया गया';

  @override
  String get caretakerReviewGoHome => 'होम पर जाएँ';

  @override
  String get caretakerReviewLoadError => 'आपकी स्थिति लोड नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get a11yCaretakerChecklistLoading => 'आपकी प्रगति लोड हो रही है';

  @override
  String get a11yCaretakerPhotoEmpty => 'अभी कोई फ़ोटो नहीं';

  @override
  String get a11yCaretakerPhotoTaken => 'आपकी फ़ोटो';

  @override
  String get a11yCaretakerIfscLookup => 'IFSC खोजा जा रहा है';
}

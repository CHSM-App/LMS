// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'LMS';

  @override
  String get appTagline => 'भरोसेमंद शिक्षकों से सीखें';

  @override
  String get loginTitle => 'लॉग इन';

  @override
  String get loginIntro =>
      'अपना मोबाइल नंबर डालें। हम एक वन-टाइम पासवर्ड भेजेंगे।';

  @override
  String get loginWelcome => 'वापस स्वागत है';

  @override
  String get loginTerms =>
      'आगे बढ़ने पर आप शर्तों और गोपनीयता नीति से सहमत हैं।';

  @override
  String get legalTermsLink => 'उपयोग की शर्तें';

  @override
  String get legalPrivacyLink => 'गोपनीयता नीति';

  @override
  String loginStep(int n, int total) {
    return 'चरण $n / $total';
  }

  @override
  String get loginStepMobile => 'मोबाइल नंबर';

  @override
  String get loginStepVerify => 'OTP जाँचें';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get mobileHint => '10 अंकों का मोबाइल नंबर';

  @override
  String get invalidMobile => 'सही 10 अंकों का मोबाइल नंबर लिखें';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String otpSentTo(String mobile) {
    return '$mobile पर OTP भेजा गया।';
  }

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get verifyLogin => 'जाँचें और लॉग इन करें';

  @override
  String resendIn(int s) {
    return '$s सेकंड में OTP फिर भेजें';
  }

  @override
  String get resendOtp => 'OTP फिर भेजें';

  @override
  String get adminWebOnly =>
      'एडमिन टूल वेबसाइट पर हैं। शिक्षकों को प्रबंधित करने के लिए वहाँ लॉग इन करें।';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get account => 'खाता';

  @override
  String hello(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get changeMobile => 'मोबाइल नंबर बदलें';

  @override
  String get newMobile => 'नया मोबाइल नंबर';

  @override
  String get mobileChanged => 'मोबाइल नंबर बदल गया';

  @override
  String get deleteAccount => 'मेरा खाता हटाएँ';

  @override
  String get deleteAccountIntro =>
      'इससे आपका नाम, मोबाइल नंबर, ईमेल और फ़ोटो हट जाएँगे। परीक्षा और उपस्थिति के रिकॉर्ड शिक्षक के पास \"हटाया गया उपयोगकर्ता\" के रूप में रहेंगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get accountDeleted => 'आपका खाता हटा दिया गया';

  @override
  String get tRequests => 'अनुरोध';

  @override
  String get tStudents => 'छात्र';

  @override
  String get tClasses => 'क्लास';

  @override
  String get tDoubts => 'संदेह';

  @override
  String get tDemoWaiting => 'लंबित डेमो अनुरोध';

  @override
  String get tEnrollWaiting => 'नामांकन के लिए रुके छात्र';

  @override
  String get tOpenDoubts => 'खुले संदेह';

  @override
  String get tActiveStudents => 'सक्रिय छात्र';

  @override
  String get tToday => 'आज की लाइव क्लास';

  @override
  String get tNoClasses => 'कोई लाइव क्लास नहीं';

  @override
  String get tClassesOnWeb => 'वेबसाइट पर क्लास तय करें; वे यहाँ दिखेंगी।';

  @override
  String get tDemoTab => 'लाइव डेमो';

  @override
  String get tEnrollTab => 'नामांकन';

  @override
  String get tNoDemos => 'कोई डेमो अनुरोध नहीं';

  @override
  String get tNoEnrollments => 'कोई इंतज़ार नहीं कर रहा';

  @override
  String get tNoStudents => 'अभी कोई छात्र नहीं';

  @override
  String get tNoDoubts => 'कोई खुला संदेह नहीं';

  @override
  String get join => 'जुड़ें';

  @override
  String get schedule => 'समय तय करें';

  @override
  String get reschedule => 'समय बदलें';

  @override
  String get sendWhatsApp => 'WhatsApp पर लिंक भेजें';

  @override
  String get waSent => 'लिंक भेजी गई ✓';

  @override
  String get waNotSent => 'WhatsApp संदेश नहीं भेजा गया';

  @override
  String get approve => 'स्वीकार करें';

  @override
  String get approveStudent => 'छात्र को स्वीकार करें';

  @override
  String approveTitle(String name) {
    return '$name को स्वीकार करें';
  }

  @override
  String get approvedMsg => 'छात्र स्वीकृत';

  @override
  String get batch => 'बैच';

  @override
  String get startDate => 'शुरुआत';

  @override
  String get endDate => 'समाप्ति';

  @override
  String get needBatch => 'बैच चुनें';

  @override
  String get needDates => 'शुरुआत और समाप्ति की तारीख चुनें';

  @override
  String get dateOrder =>
      'समाप्ति की तारीख शुरुआत के बाद या उसी दिन होनी चाहिए';

  @override
  String get needWhen => 'तारीख और समय चुनें';

  @override
  String get minReason => 'कम से कम 5 अक्षर लिखें';

  @override
  String get requiredField => 'यह फ़ील्ड ज़रूरी है';

  @override
  String accessUntil(String date) {
    return '$date तक एक्सेस';
  }

  @override
  String get attendance => 'उपस्थिति';

  @override
  String get markAllPresent => 'सभी उपस्थित';

  @override
  String presentCount(int present, int total) {
    return '$total में से $present उपस्थित';
  }

  @override
  String get present => 'उपस्थित';

  @override
  String get absent => 'अनुपस्थित';

  @override
  String get saveAttendance => 'उपस्थिति सहेजें';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get reply => 'उत्तर दें';

  @override
  String replyTo(String name) {
    return '$name को उत्तर';
  }

  @override
  String get yourReply => 'आपका उत्तर';

  @override
  String get sendReply => 'उत्तर भेजें';

  @override
  String get replySent => 'उत्तर भेजा गया';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get sHome => 'होम';

  @override
  String get sExams => 'परीक्षाएँ';

  @override
  String get sClasses => 'क्लास';

  @override
  String get sDoubts => 'संदेह';

  @override
  String get sMore => 'और';

  @override
  String get sNextUp => 'अगला';

  @override
  String get sContinue => 'जारी रखें';

  @override
  String get sMyCourses => 'मेरे कोर्स';

  @override
  String get sNoCourses => 'आपने अभी किसी कोर्स में नामांकन नहीं किया है।';

  @override
  String get sBrowse => 'कोर्स देखें';

  @override
  String sUntil(String date) {
    return '$date तक एक्सेस';
  }

  @override
  String get sReadOnly =>
      'आपके शिक्षक का खाता निष्क्रिय है। आप पूरे किए गए पाठ अब भी खोल सकते हैं।';

  @override
  String get sUpcoming => 'आगामी लाइव क्लास';

  @override
  String get sNoUpcoming => 'कोई आगामी लाइव क्लास नहीं';

  @override
  String get sRequests => 'आपके भेजे अनुरोध';

  @override
  String get sLessons => 'पाठ';

  @override
  String get sMarkComplete => 'पूरा हुआ चिह्नित करें';

  @override
  String get sCompleted => 'पूरा';

  @override
  String get sOpenNotes => 'नोट्स खोलें';

  @override
  String get sOpenLink => 'लिंक खोलें';

  @override
  String get sWatchOnSite => 'वीडियो देखें';

  @override
  String get sNoLessons => 'अभी कोई पाठ नहीं';

  @override
  String get sLocked => 'बंद';

  @override
  String get sDownload => 'डाउनलोड';

  @override
  String get sDownloaded => 'डाउनलोड हो गया';

  @override
  String sDownloading(String pct) {
    return 'डाउनलोड हो रहा है $pct%';
  }

  @override
  String get sPaused => 'रोका गया';

  @override
  String get sQueued => 'प्रतीक्षा में…';

  @override
  String get sWaitingWifi => 'Wi-Fi की प्रतीक्षा';

  @override
  String sNotEnoughSpace(String mb) {
    return 'पर्याप्त जगह नहीं है। $mb MB जगह खाली करें';
  }

  @override
  String get sDeviceLimit =>
      'डाउनलोड 2 डिवाइस पर ही चलते हैं। प्रोफ़ाइल → डाउनलोड में से एक हटाएँ।';

  @override
  String get sDownloadFailed => 'डाउनलोड नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get sLicenseExpired => 'ऑफ़लाइन देखते रहने के लिए इंटरनेट से जुड़ें';

  @override
  String sRemoved(String title, String reason) {
    return 'हटाया गया: $title ($reason)';
  }

  @override
  String get sReasonSubscription => 'सदस्यता समाप्त';

  @override
  String get sReasonTeacher => 'शिक्षक निष्क्रिय';

  @override
  String get sReasonPaused => 'एक्सेस रोका गया';

  @override
  String get sReasonDevice => 'डिवाइस हटाया गया';

  @override
  String get sReasonOther => 'अब उपलब्ध नहीं';

  @override
  String get sDownloads => 'डाउनलोड';

  @override
  String get sNoDownloads => 'कोई डाउनलोड किया गया वीडियो नहीं';

  @override
  String sStorageUsed(String size) {
    return 'इस फ़ोन पर $size उपयोग में';
  }

  @override
  String get sWifiOnly => 'केवल Wi-Fi पर डाउनलोड करें';

  @override
  String get sDeleteAll => 'सब हटाएँ';

  @override
  String get sDelete => 'हटाएँ';

  @override
  String get sPause => 'रोकें';

  @override
  String get sResume => 'फिर शुरू करें';

  @override
  String sExpires(String date) {
    return '$date तक ऑफ़लाइन देखें';
  }

  @override
  String get sDevices => 'डाउनलोड वाले डिवाइस';

  @override
  String get sRemove => 'हटाएँ';

  @override
  String get sThisDevice => 'यह फ़ोन';

  @override
  String get sChooseCourse => 'कोर्स चुनें';

  @override
  String get sStart => 'शुरू करें';

  @override
  String get sResumeExam => 'जारी रखें';

  @override
  String get sFinalLocked =>
      'अंतिम परीक्षा खोलने के लिए सभी यूनिट टेस्ट पूरे करें।';

  @override
  String get sNoAttempts => 'कोई प्रयास शेष नहीं';

  @override
  String sAttemptsLeft(String n) {
    return 'शेष प्रयास: $n';
  }

  @override
  String sBest(String pct) {
    return 'सर्वश्रेष्ठ: $pct%';
  }

  @override
  String get sViewResult => 'परिणाम देखें';

  @override
  String get sNoExams => 'अभी कोई परीक्षा नहीं';

  @override
  String get sSearchExams => 'परीक्षा खोजें';

  @override
  String get sExamsTodo => 'देनी हैं';

  @override
  String get sExamsDone => 'पूरी';

  @override
  String get sExamsLocked => 'बंद';

  @override
  String sQuestionN(String n) {
    return 'प्रश्न $n';
  }

  @override
  String get sYourAnswer => 'आपका उत्तर';

  @override
  String sAnswered(String n, int total) {
    return '$total में से $n उत्तर दिए';
  }

  @override
  String get sSaving => 'सहेजा जा रहा है…';

  @override
  String get sSaved => 'सहेजा गया';

  @override
  String get sOffline => 'ऑफ़लाइन — उत्तर बाद में भेजे जाएँगे';

  @override
  String get sSubmit => 'परीक्षा सबमिट करें';

  @override
  String get sSubmitTitle => 'परीक्षा सबमिट करें?';

  @override
  String sSubmitBody(String n, int total) {
    return 'आपने $total में से $n प्रश्नों के उत्तर दिए। सबमिट के बाद उत्तर नहीं बदल सकेंगे।';
  }

  @override
  String get sKeepGoing => 'उत्तर देते रहें';

  @override
  String get sSubmitNow => 'अभी सबमिट करें';

  @override
  String get sLeaveTitle => 'परीक्षा छोड़ें?';

  @override
  String get sLeaveBody =>
      'बाहर जाने पर भी टाइमर चलता रहता है। परीक्षा खत्म करने के लिए अभी सबमिट करें, या रुककर उत्तर देते रहें।';

  @override
  String get sStay => 'परीक्षा में ही रहें';

  @override
  String get sSubmitAndLeave => 'सबमिट करें और बाहर जाएँ';

  @override
  String get sCorrect => 'सही';

  @override
  String get sWrong => 'गलत';

  @override
  String sTimeLeft(String time) {
    return 'बचा समय $time';
  }

  @override
  String get sResult => 'परिणाम';

  @override
  String sRank(String rank, String of) {
    return '$of में से रैंक $rank';
  }

  @override
  String get sPassed => 'उत्तीर्ण';

  @override
  String get sFailed => 'अनुत्तीर्ण';

  @override
  String get sAuto => 'समय खत्म होने पर अपने-आप सबमिट हुआ';

  @override
  String get sReview => 'उत्तर समीक्षा';

  @override
  String get sSolutionImage => 'हल की फ़ोटो';

  @override
  String get sCorrectAnswer => 'सही उत्तर';

  @override
  String get sNotAnswered => 'उत्तर नहीं दिया';

  @override
  String get sAskDoubt => 'संदेह पूछें';

  @override
  String get sQuestion => 'आपका प्रश्न';

  @override
  String get sSendToTeacher => 'शिक्षक को भेजें';

  @override
  String get sDoubtSent => 'संदेह शिक्षक को भेजा गया';

  @override
  String get sNoDoubts => 'आपने अभी कोई संदेह नहीं पूछा';

  @override
  String get sWaitingReply => 'शिक्षक के उत्तर की प्रतीक्षा';

  @override
  String get sProgress => 'प्रगति';

  @override
  String sLessonsDone(String done, int total) {
    return '$total में से $done पाठ पूरे';
  }

  @override
  String sAttendance(String pct, String attended, String held) {
    return 'उपस्थिति: $pct% ($held में से $attended क्लास)';
  }

  @override
  String get sProfile => 'प्रोफ़ाइल';

  @override
  String get sName => 'नाम';

  @override
  String get sEducation => 'शिक्षा';

  @override
  String get sClass => 'कक्षा';

  @override
  String get sCity => 'शहर';

  @override
  String get sEmail => 'ईमेल';

  @override
  String get sLanguage => 'भाषा';

  @override
  String get sNotifications => 'सूचनाएँ';

  @override
  String get sNoNotifications => 'कोई सूचना नहीं';

  @override
  String get sMarkAllRead => 'सभी को पढ़ा हुआ चिह्नित करें';

  @override
  String get sLiveClasses => 'लाइव क्लास';

  @override
  String sOptional(String label) {
    return '$label (वैकल्पिक)';
  }

  @override
  String get pCourses => 'कोर्स';

  @override
  String get pSearch => 'कोर्स खोजें';

  @override
  String get pNoResults => 'आपकी खोज से कोई कोर्स नहीं मिला';

  @override
  String get pNoResultsHint =>
      'कोई दूसरा शब्द आज़माएँ, या सभी कोर्स देखने के लिए खोज मिटाएँ।';

  @override
  String get pClearSearch => 'खोज मिटाएँ';

  @override
  String get pAll => 'सभी विषय';

  @override
  String get pAllLanguages => 'सभी भाषाएँ';

  @override
  String get pFreeDemo => 'मुफ़्त लाइव डेमो';

  @override
  String get pAbout => 'इस कोर्स के बारे में';

  @override
  String get pSeeAll => 'सभी देखें';

  @override
  String get sLatestExam => 'ताज़ा परीक्षा';

  @override
  String get sExamNotStarted => 'शुरू नहीं की';

  @override
  String get sExamInProgress => 'जारी है';

  @override
  String get sExamCompleted => 'पूरी हुई';

  @override
  String get sExamClosed => 'बंद';

  @override
  String get sExamNotOpen => 'अभी खुली नहीं';

  @override
  String get sAllExams => 'सभी परीक्षाएँ';

  @override
  String sAllClasses(int n) {
    return 'सभी क्लास ($n)';
  }

  @override
  String get sLiveNow => 'अभी लाइव';

  @override
  String get sDiscover => 'नए कोर्स देखें';

  @override
  String get onbTitle1 => 'भरोसेमंद शिक्षकों से सीखें';

  @override
  String get onbBody1 =>
      'अपने शिक्षक की लाइव क्लास, रिकॉर्डेड पाठ और नोट्स, अपनी पसंदीदा भाषा में।';

  @override
  String get onbTitle2 => 'अभ्यास करें और खुद को परखें';

  @override
  String get onbBody2 =>
      'टेस्ट और फाइनल परीक्षा, तुरंत नतीजे, आपकी रैंक और हर उत्तर की समीक्षा।';

  @override
  String get onbTitle3 => 'ऑफ़लाइन भी सीखते रहें';

  @override
  String get onbBody3 =>
      'वाई-फ़ाई पर पाठ डाउनलोड करें और बिना इंटरनेट देखें। ऑनलाइन आते ही आपकी प्रगति सेव हो जाती है।';

  @override
  String get onbNext => 'आगे';

  @override
  String get onbSkip => 'छोड़ें';

  @override
  String get onbStart => 'शुरू करें';

  @override
  String get sYourAccount => 'आपका खाता';

  @override
  String get tNeedsAttention => 'आपके ध्यान की ज़रूरत';

  @override
  String get pDemoBadge => 'मुफ़्त डेमो';

  @override
  String pResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कोर्स',
      one: '1 कोर्स',
    );
    return '$_temp0';
  }

  @override
  String get pLangEn => 'अंग्रेज़ी';

  @override
  String get pLangMr => 'मराठी';

  @override
  String get pLangHi => 'हिंदी';

  @override
  String pBy(String teacher) {
    return '$teacher द्वारा';
  }

  @override
  String get pDemoVideos => 'डेमो वीडियो';

  @override
  String get pWatchDemo => 'मुफ़्त डेमो देखें';

  @override
  String get pIncludes => 'इस कोर्स में क्या है';

  @override
  String get pReadMore => 'और पढ़ें';

  @override
  String get pReadLess => 'कम दिखाएँ';

  @override
  String get pStatDuration => 'अवधि';

  @override
  String get pStatSubjects => 'विषय';

  @override
  String get pStatModules => 'मॉड्यूल';

  @override
  String get pStatBatches => 'बैच';

  @override
  String pIncSubjects(int s, int m) {
    return '$s विषय · $m मॉड्यूल';
  }

  @override
  String pIncBatches(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'चुनने के लिए $n बैच',
      one: 'चुनने के लिए 1 बैच',
    );
    return '$_temp0';
  }

  @override
  String get pIncDemo => 'पहले आज़माने के लिए मुफ़्त डेमो वीडियो';

  @override
  String get pIncDoubts => 'शिक्षक से कभी भी सवाल पूछें';

  @override
  String get pCurriculum => 'आप क्या सीखेंगे';

  @override
  String get pBatches => 'बैच';

  @override
  String get pRequestDemo => 'लाइव डेमो का अनुरोध करें';

  @override
  String get pEnroll => 'अभी नामांकन करें';

  @override
  String get pEnrolledBadge => 'नामांकित';

  @override
  String get pRequestedBadge => 'अनुरोध भेजा';

  @override
  String get pEnrolledNote => 'आप इस कोर्स में नामांकित हैं।';

  @override
  String get pGoToCourse => 'कोर्स पर जाएँ';

  @override
  String get pPendingTitle => 'अनुरोध भेजा गया';

  @override
  String pPendingNote(String teacher) {
    return '$teacher की मंज़ूरी का इंतज़ार है। मंज़ूरी मिलते ही आपको बताएँगे।';
  }

  @override
  String pRejectedNote(String reason) {
    return 'आपका पिछला अनुरोध अस्वीकार हुआ: $reason';
  }

  @override
  String get pRejectedNoReason => 'आपका पिछला अनुरोध अस्वीकार हुआ।';

  @override
  String get pEnrollAgain => 'नया अनुरोध भेजें';

  @override
  String get pBlockedNote =>
      'शिक्षक ने इस कोर्स में आपको नामांकन की अनुमति नहीं दी है।';

  @override
  String get pDemoSent => 'अनुरोध भेजा गया। शिक्षक डेमो का समय आपको बताएँगे।';

  @override
  String get pPreferredTime => 'पसंद का समय';

  @override
  String get pMessage => 'संदेश';

  @override
  String get pAcceptTerms => 'मैं नियम और गोपनीयता नीति स्वीकार करता/करती हूँ';

  @override
  String get pWhatsAppOk => 'क्लास के लिंक WhatsApp पर भेजें';

  @override
  String get pNeedTerms =>
      'आगे बढ़ने के लिए नियम और गोपनीयता नीति स्वीकार करें';

  @override
  String get pContinue => 'आगे';

  @override
  String get pCreateAccount => 'अपना छात्र खाता बनाएँ';

  @override
  String get pHaveAccount => 'पहले से खाता है? लॉग इन करें';

  @override
  String get pNewHere => 'नए हैं? खाता बनाएँ';

  @override
  String get pEnrollSend => 'नामांकन अनुरोध भेजें';

  @override
  String pEnrollSent(String teacher) {
    return 'अनुरोध भेजा गया। $teacher के स्वीकार करने पर आपको सूचित किया जाएगा।';
  }

  @override
  String get pLoginToEnroll => 'नामांकन के लिए लॉग इन करें या खाता बनाएँ।';

  @override
  String get pOpenVideo => 'वीडियो चलाएँ';

  @override
  String get pCreate => 'खाता बनाएँ';

  @override
  String get sWatchOffline => 'ऑफ़लाइन देखें';

  @override
  String get sNeedCourse => 'कोर्स चुनें';

  @override
  String get sDemoTitle => 'लाइव डेमो अनुरोध';

  @override
  String get sVideoDone => 'वीडियो समाप्त';

  @override
  String get sSave => 'सहेजें';

  @override
  String get sLiveUpcoming => 'आने वाली';

  @override
  String get sLiveEnded => 'समाप्त';

  @override
  String get sLiveRecorded => 'रिकॉर्ड की गई';

  @override
  String get sLiveCancelled => 'रद्द';

  @override
  String get sLiveJoin => 'क्लास में जुड़ें';

  @override
  String get sLiveRecordingSoon => 'रिकॉर्डिंग जल्द आएगी';

  @override
  String sLiveStartsAt(String when) {
    return 'शुरुआत $when';
  }

  @override
  String get sLiveCancelledText => 'यह क्लास रद्द हो गई है।';

  @override
  String get sLiveJoinOpens => 'क्लास से 10 मिनट पहले जुड़ें बटन दिखेगा।';

  @override
  String get sLiveJoinSoon => 'क्लास से 10 मिनट पहले जुड़ सकेंगे';

  @override
  String get tAddMeetLink => 'Meet लिंक जोड़ें';

  @override
  String get tGenerateLink => 'लिंक बनाएँ';

  @override
  String get tMeetLinkLabel => 'Google Meet लिंक';

  @override
  String get tMeetLinkHint =>
      'meet.google.com खोलें, मीटिंग बनाएँ और उसका लिंक यहाँ पेस्ट करें।';

  @override
  String get tSaveLink => 'लिंक सहेजें';

  @override
  String get sLiveWaitingForLink => 'शिक्षक जल्द ही लिंक देंगे';

  @override
  String get sLiveUnscheduled => 'अभी समय तय नहीं';

  @override
  String get sLiveScheduleSoon => 'समय जल्द बताया जाएगा';

  @override
  String get tLiveSchedule => 'लाइव शेड्यूल';

  @override
  String get tLiveScheduleIntro =>
      'इस बैच के लिए हर लाइव पाठ की तारीख तय करें। बाद में तय करनी हो तो पाठ खाली छोड़ें।';

  @override
  String get tLiveScheduleEmpty => 'इस कोर्स में अभी कोई लाइव पाठ नहीं है';

  @override
  String get tLiveScheduleSave => 'शेड्यूल सेव करें';

  @override
  String get tLiveScheduleNothing => 'कम से कम एक पाठ की तारीख भरें';

  @override
  String get tSetDate => 'तारीख तय करें';

  @override
  String get tChooseCourse => 'कोर्स';

  @override
  String get tChooseBatch => 'बैच';

  @override
  String get tOpenSchedule => 'शेड्यूल खोलें';

  @override
  String get tAddLiveClass => 'लाइव क्लास जोड़ें';

  @override
  String get tEditLiveClass => 'लाइव क्लास बदलें';

  @override
  String get tAllBatches => 'सभी बैच';

  @override
  String get tAllCourses => 'सभी कोर्स';

  @override
  String get tAllDates => 'तारीख से फ़िल्टर करें';

  @override
  String get tTopic => 'विषय';

  @override
  String get tWhen => 'तारीख और समय';

  @override
  String get tDuration => 'अवधि (मिनट)';

  @override
  String get tSaveClass => 'क्लास सेव करें';

  @override
  String get tCancelClass => 'क्लास रद्द करें';

  @override
  String get tCancelClassAsk =>
      'यह क्लास रद्द करें? विद्यार्थियों को यह रद्द दिखेगा।';

  @override
  String get tKeepClass => 'रहने दें';

  @override
  String get tEditClass => 'बदलें';

  @override
  String get tPickDateTime => 'तारीख और समय चुनें';

  @override
  String get tClassSaved => 'क्लास सेव हो गया';

  @override
  String get tClassCancelled => 'क्लास रद्द हो गया';

  @override
  String get tDurationInvalid => '5 से 600 मिनट डालें';

  @override
  String get pushOpen => 'खोलें';

  @override
  String get liveMic => 'माइक';

  @override
  String get liveCamera => 'कैमरा';

  @override
  String get liveShareScreen => 'स्क्रीन शेयर करें';

  @override
  String get liveStopShare => 'शेयरिंग रोकें';

  @override
  String get liveChat => 'चैट';

  @override
  String get liveLeave => 'बाहर निकलें';

  @override
  String get liveEndClass => 'क्लास समाप्त करें';

  @override
  String get liveBack => 'वापस';

  @override
  String get liveConnecting => 'क्लास में शामिल हो रहे हैं…';

  @override
  String get liveRoomFailed =>
      'क्लास में शामिल नहीं हो सके। कृपया फिर से कोशिश करें।';

  @override
  String get liveChatHint => 'संदेश लिखें';

  @override
  String get liveSharingNoticeTitle => 'आपकी स्क्रीन शेयर हो रही है';

  @override
  String get liveSharingNoticeText =>
      'क्लास में सभी आपकी स्क्रीन देख सकते हैं।';

  @override
  String get tStartClass => 'क्लास शुरू करें';

  @override
  String get liveBadge => 'लाइव';

  @override
  String get liveYou => 'आप';

  @override
  String get liveFlip => 'पलटें';

  @override
  String liveParticipants(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n प्रतिभागी',
      one: '1 प्रतिभागी',
    );
    return '$_temp0';
  }

  @override
  String get fFilters => 'फ़िल्टर';

  @override
  String get fReset => 'रीसेट';

  @override
  String fShowResults(String n) {
    return 'परिणाम देखें ($n)';
  }

  @override
  String get fTeacher => 'शिक्षक';

  @override
  String get pMore => 'और';

  @override
  String get mSecLearning => 'पढ़ाई';

  @override
  String get mSecSettings => 'मदद और सेटिंग्स';

  @override
  String get mViewProfile => 'प्रोफ़ाइल देखें';

  @override
  String get mLogoutTitle => 'लॉग आउट करें?';

  @override
  String get mLogoutBody =>
      'दोबारा लॉगिन करने के लिए आपका मोबाइल नंबर और OTP चाहिए होगा।';

  @override
  String get pfEdit => 'बदलें';

  @override
  String get sAgoNow => 'अभी';

  @override
  String sAgoMin(int n) {
    return '$n मिनट पहले';
  }

  @override
  String sAgoHour(int n) {
    return '$n घंटे पहले';
  }

  @override
  String sAgoDay(int n) {
    return '$n दिन पहले';
  }

  @override
  String get sTabUpcoming => 'आगामी';

  @override
  String get sTabPast => 'पिछली';

  @override
  String get sNoPast => 'पिछले 90 दिनों में कोई पिछली क्लास नहीं';

  @override
  String get sPresent => 'उपस्थित';

  @override
  String get sAbsent => 'अनुपस्थित';

  @override
  String get sWatchRecording => 'रिकॉर्डिंग देखें';

  @override
  String get tEnrolled => 'नामांकन';

  @override
  String get tCalendar => 'कैलेंडर';

  @override
  String get tManage => 'एक्सेस प्रबंधित करें';

  @override
  String get tAccessOn => 'एक्सेस चालू है';

  @override
  String get tAccessHint => 'छात्र को हटाए बिना रोकने के लिए एक्सेस बंद करें।';

  @override
  String get tNoClassesMonth => 'इस महीने किसी कक्षा की उपस्थिति नहीं ली गई।';

  @override
  String get tSave => 'सहेजें';

  @override
  String get tPrograms => 'कार्यक्रम';

  @override
  String get tAddProgram => 'कार्यक्रम जोड़ें';

  @override
  String get tEditProgram => 'कार्यक्रम बदलें';

  @override
  String get tProgramTitle => 'शीर्षक';

  @override
  String get tNoPrograms => 'अभी कोई कार्यक्रम नहीं';

  @override
  String get tEdit => 'बदलें';

  @override
  String get tDelete => 'हटाएँ';

  @override
  String get tDeleteAsk => 'इसे हटाएँ? यह वापस नहीं होगा।';

  @override
  String get tCourse => 'कोर्स';

  @override
  String get tOptional => 'वैकल्पिक';

  @override
  String get tMoreMenu => 'शिक्षण टूल';

  @override
  String get tProfile => 'सार्वजनिक प्रोफ़ाइल';

  @override
  String get tProfileSub => 'आपके सार्वजनिक पेज पर छात्रों को क्या दिखता है।';

  @override
  String get tAboutYou => 'आपके बारे में';

  @override
  String get tName => 'नाम';

  @override
  String get tEmail => 'ईमेल';

  @override
  String get tSubjects => 'आप जो विषय पढ़ाते हैं';

  @override
  String get tSubjectsHint => 'उदाहरण: गणित, विज्ञान';

  @override
  String get tExperience => 'अनुभव (वर्ष)';

  @override
  String get tQualification => 'योग्यता';

  @override
  String get tTeachLangs => 'पढ़ाने की भाषाएँ';

  @override
  String get tTeachLangsHint => 'उदाहरण: मराठी, अंग्रेज़ी';

  @override
  String get tBio => 'मेरे बारे में';

  @override
  String get tYourPhoto => 'आपकी फ़ोटो';

  @override
  String get tChoosePhoto => 'फ़ोटो चुनें';

  @override
  String get tPublicPage => 'सार्वजनिक पेज';

  @override
  String get tSlug => 'प्रोफ़ाइल पता';

  @override
  String get tSlugHint =>
      'छोटे अंग्रेज़ी अक्षर, अंक और डैश, उदाहरण suresh-patil';

  @override
  String get tIntroVideo => 'परिचय वीडियो लिंक';

  @override
  String get tWebsite => 'वेबसाइट';

  @override
  String get tYoutube => 'YouTube';

  @override
  String get tFacebook => 'Facebook';

  @override
  String get tInstagram => 'Instagram';

  @override
  String get tLinkedin => 'LinkedIn';

  @override
  String get tCourseFees => 'कोर्स शुल्क';

  @override
  String get tFeeHint =>
      'कोर्स पेज पर दिखेगा। इस साइट पर कोई भुगतान नहीं होता।';

  @override
  String get tFeePlaceholder => 'उदाहरण: ₹3000 / वर्ष';

  @override
  String get tSaveFees => 'शुल्क सहेजें';

  @override
  String get tNoCoursesFee => 'शुल्क तय करने के लिए पहले कोर्स बनाएं।';

  @override
  String get tSaveChanges => 'बदलाव सहेजें';

  @override
  String get tUploadFailed => 'अपलोड विफल। फिर कोशिश करें।';

  @override
  String get tViewPublic => 'सार्वजनिक पेज देखें';

  @override
  String get tCNew => 'नया कोर्स';

  @override
  String get tCSearch => 'कोर्स खोजें';

  @override
  String get tCFilterAll => 'सभी';

  @override
  String get tCNoMatch => 'आपकी खोज से मेल खाता कोई कोर्स नहीं है।';

  @override
  String get tCStatTotal => 'कुल कोर्स';

  @override
  String get tCStatPublished => 'प्रकाशित';

  @override
  String get tCStatDrafts => 'ड्राफ़्ट';

  @override
  String get tCStatLessons => 'कुल पाठ';

  @override
  String get tCCreateDraft => 'ड्राफ़्ट बनाएँ';

  @override
  String get tCTitle => 'कोर्स का नाम';

  @override
  String get tCSubject => 'विषय';

  @override
  String get tCLanguage => 'पढ़ाने की भाषा';

  @override
  String get tCDescription => 'पूरा विवरण';

  @override
  String get tCLessons => 'पाठ';

  @override
  String get tCEmpty =>
      'अभी कोई कोर्स नहीं। शुरू करने के लिए पहला कोर्स बनाएँ।';

  @override
  String get tCLangEn => 'अंग्रेज़ी';

  @override
  String get tCLangMr => 'मराठी';

  @override
  String get tCLangHi => 'हिंदी';

  @override
  String get tCLangOther => 'अन्य';

  @override
  String get tCBasics => 'कोर्स की जानकारी';

  @override
  String get tCDuration => 'अवधि';

  @override
  String get tCDurationHint => 'उदाहरण: 10 महीने';

  @override
  String get tCFee => 'शुल्क (केवल दिखाने के लिए)';

  @override
  String get tCFeeHint =>
      'कोर्स पेज पर दिखेगा। इस साइट पर कोई भुगतान नहीं होता।';

  @override
  String get tCThumbnail => 'थंबनेल';

  @override
  String get tCThumbnailUpload => 'थंबनेल अपलोड करें';

  @override
  String get tCThumbnailHint =>
      '16:9 चित्र, कम से कम 1280×720, 5 MB तक। चित्र न देने पर कोर्स के नाम वाला कवर अपने आप बन जाएगा।';

  @override
  String get tCDemoVideos => 'डेमो वीडियो';

  @override
  String get tCDemoHint =>
      'डेमो वीडियो 1 ज़रूरी है, डेमो वीडियो 2 वैकल्पिक है। बिना लॉग इन कोई भी देख सकता है।';

  @override
  String get tCDemo1 => 'डेमो वीडियो 1';

  @override
  String get tCDemo2 => 'डेमो वीडियो 2';

  @override
  String get tCPublish => 'कोर्स प्रकाशित करें';

  @override
  String get tCUnpublish => 'ड्राफ़्ट में वापस करें';

  @override
  String get tCPublished => 'कोर्स प्रकाशित हुआ';

  @override
  String get tCUnpublished => 'कोर्स ड्राफ़्ट में वापस किया गया';

  @override
  String get tCLiveNote => 'यह कोर्स सार्वजनिक साइट पर दिख रहा है।';

  @override
  String get tCNotReady => 'प्रकाशित करने से पहले यह पूरा करें:';

  @override
  String get tCMissingTitle => 'कोर्स का नाम लिखें';

  @override
  String get tCMissingDescription => 'विवरण लिखें';

  @override
  String get tCMissingDemo => 'डेमो वीडियो 1 जोड़ें';

  @override
  String get tCMissingContent => 'पाठ्यक्रम में कम से कम एक पाठ जोड़ें';

  @override
  String get tCTabDetails => 'जानकारी';

  @override
  String get tCTabCurriculum => 'पाठ्यक्रम';

  @override
  String get tCTabBatches => 'बैच';

  @override
  String get tCDuplicate => 'कोर्स की कॉपी बनाएँ';

  @override
  String get tCDuplicateBody =>
      'उन्हीं मॉड्यूल और पाठों के साथ नया ड्राफ़्ट बनेगा। लाइव पाठ बिना तारीख और रिकॉर्डिंग के आएँगे। बैच, विद्यार्थी और परीक्षाएँ कॉपी नहीं होतीं।';

  @override
  String get tCDuplicated => 'कोर्स की कॉपी बन गई';

  @override
  String get tBIntro =>
      'बैच छात्रों को समय के हिसाब से समूह में रखते हैं। सभी बैच को वही पाठ दिखते हैं; लाइव क्लास और परीक्षा एक बैच के लिए हो सकती हैं।';

  @override
  String get tBAdd => 'बैच जोड़ें';

  @override
  String tBEdit(String name) {
    return '$name बदलें';
  }

  @override
  String get tBSave => 'बैच सहेजें';

  @override
  String get tBName => 'बैच का नाम';

  @override
  String get tBNameHint => 'उदाहरण: सुबह का बैच';

  @override
  String get tBTiming => 'समय';

  @override
  String get tBTimingHint => 'उदाहरण: सोम–शुक्र सुबह 7–8';

  @override
  String get tBMax => 'अधिकतम छात्र';

  @override
  String get tBEmpty => 'अभी कोई बैच नहीं';

  @override
  String get tBLiveSchedule => 'लाइव शेड्यूल';

  @override
  String get tStDraft => 'ड्राफ़्ट';

  @override
  String get tStPublished => 'प्रकाशित';

  @override
  String get tStActive => 'सक्रिय';

  @override
  String get tStClosed => 'बंद';

  @override
  String get tVSource => 'वीडियो स्रोत';

  @override
  String get tVChoose => 'वीडियो कैसे जोड़ें चुनें';

  @override
  String get tVUpload => 'MP4 फ़ाइल अपलोड करें';

  @override
  String get tVLink => 'वीडियो लिंक';

  @override
  String get tVChooseFile => 'MP4 फ़ाइल चुनें';

  @override
  String get tVUploadHint =>
      '500 MB तक। कनेक्शन टूटने पर अपलोड वहीं से आगे चलेगा जहाँ रुका था।';

  @override
  String tVInvalid(String name) {
    return 'सही $name लिंक लिखें';
  }

  @override
  String get tVOnlyMp4 => 'केवल MP4 वीडियो अपलोड हो सकते हैं';

  @override
  String get tVTooBig =>
      'वीडियो 500 MB तक हो सकते हैं। लंबे वीडियो के लिए YouTube, Vimeo या Bunny लिंक का उपयोग करें।';

  @override
  String get tVUploaded => 'वीडियो अपलोड हुआ';

  @override
  String get tCourses => 'कोर्स';

  @override
  String get tStatus => 'स्थिति';

  @override
  String get tKAddSubject => 'विषय जोड़ें';

  @override
  String get tKEditSubject => 'विषय बदलें';

  @override
  String get tKAddModule => 'मॉड्यूल जोड़ें';

  @override
  String get tKEditModule => 'मॉड्यूल बदलें';

  @override
  String get tKAddLesson => 'पाठ जोड़ें';

  @override
  String get tKEditLesson => 'पाठ बदलें';

  @override
  String get tKDescription => 'विवरण';

  @override
  String get tKLessonTitle => 'पाठ का नाम';

  @override
  String get tKType => 'प्रकार';

  @override
  String get tKTypeVideo => 'वीडियो';

  @override
  String get tKTypePdf => 'PDF नोट्स';

  @override
  String get tKTypeLink => 'लिंक';

  @override
  String get tKTypeLive => 'लाइव क्लास';

  @override
  String get tKPdfFile => 'PDF फ़ाइल';

  @override
  String get tKPdfHint => '20 MB तक';

  @override
  String get tKPdfReady => 'PDF अपलोड हुई';

  @override
  String get tKLinkUrl => 'वेब पता';

  @override
  String get tKFreePreview => 'मुफ़्त पूर्वावलोकन (कोई भी खोल सकता है)';

  @override
  String get tKFree => 'मुफ़्त पूर्वावलोकन';

  @override
  String get tKNeedVideo => 'पहले वीडियो जोड़ें';

  @override
  String get tKNeedPdf => 'पहले PDF अपलोड करें';

  @override
  String get tKEmpty => 'अभी कोई विषय नहीं';

  @override
  String get tKEmptyBody => 'मॉड्यूल जोड़ें, फिर उसमें पाठ जोड़ें।';

  @override
  String get tKModules => 'मॉड्यूल';

  @override
  String get tKDefaultSubject => 'कोर्स';

  @override
  String tKMoveUp(String name) {
    return '$name ऊपर करें';
  }

  @override
  String tKMoveDown(String name) {
    return '$name नीचे करें';
  }

  @override
  String get tKName => 'नाम';

  @override
  String get tKDateOptionalHint =>
      'हर बैच की तारीख बाद में तय करनी हो तो खाली छोड़ें';

  @override
  String get tKNeedDateForBatch => 'इस बैच के लिए तारीख और समय चुनें';

  @override
  String get tKAddBatch => 'बैच जोड़ें';

  @override
  String tKAddBatchTitle(String title) {
    return '$title किसी बैच के लिए तय करें';
  }

  @override
  String tKDeleteLiveTitle(String title) {
    return '$title हटाएँ?';
  }

  @override
  String tKDeleteLiveBody(String batches) {
    return 'यह पाठ हर बैच के लिए हट जाएगा: $batches.';
  }

  @override
  String get tKAddRecording => 'रिकॉर्डिंग जोड़ें';

  @override
  String get tKRemoveRecording => 'रिकॉर्डिंग हटाएँ';

  @override
  String get tKRecording => 'रिकॉर्डिंग';

  @override
  String get tKStageUpcoming => 'आने वाली';

  @override
  String get tKStageLive => 'अभी लाइव';

  @override
  String get tKStageEnded => 'समाप्त';

  @override
  String get tKStageRecorded => 'रिकॉर्ड की गई';

  @override
  String get tKStageCancelled => 'रद्द';

  @override
  String get tKStageUnscheduled => 'अभी समय तय नहीं';

  @override
  String get tKMeetHint =>
      'वैकल्पिक। लिंक पेस्ट करें या \"लिंक बनाएँ\" दबाएँ। बाद में Live classes से भी बना सकते हैं।';

  @override
  String get tKGenerateNeedsDate => '(पहले तारीख भरें)';

  @override
  String get tQBank => 'प्रश्न बैंक';

  @override
  String get tQAdd => 'प्रश्न जोड़ें';

  @override
  String get tQEdit => 'प्रश्न बदलें';

  @override
  String get tQSave => 'प्रश्न सहेजें';

  @override
  String get tQSaved => 'प्रश्न सहेजा गया';

  @override
  String get tQArchivedMsg =>
      'प्रश्न संग्रहीत किया गया (यह पहले से परीक्षा में इस्तेमाल हुआ था)';

  @override
  String get tQDeletedMsg => 'प्रश्न हटाया गया';

  @override
  String get tQChooseCourse => 'कोर्स चुनें';

  @override
  String get tQChooseModule => 'मॉड्यूल चुनें';

  @override
  String get tQModule => 'मॉड्यूल';

  @override
  String get tQPickModule => 'प्रश्न बैंक देखने के लिए कोर्स और मॉड्यूल चुनें';

  @override
  String get tQEmpty => 'इस मॉड्यूल में अभी कोई प्रश्न नहीं';

  @override
  String get tQType => 'प्रश्न का प्रकार';

  @override
  String get tQDifficulty => 'कठिनाई';

  @override
  String get tQQuestion => 'प्रश्न';

  @override
  String get tQTypeMcq => 'बहुविकल्पीय';

  @override
  String get tQTypeTf => 'सही / गलत';

  @override
  String get tQTypeFill => 'रिक्त स्थान भरें';

  @override
  String get tQTypeMulti => 'एक से अधिक सही';

  @override
  String get tQEasy => 'आसान';

  @override
  String get tQMedium => 'मध्यम';

  @override
  String get tQHard => 'कठिन';

  @override
  String get tQOptionsMcq => 'विकल्प (एक सही उत्तर चुनें)';

  @override
  String get tQOptionsMulti => 'विकल्प (सभी सही उत्तर चुनें)';

  @override
  String tQOption(String letter) {
    return 'विकल्प $letter';
  }

  @override
  String get tQCorrect => 'सही';

  @override
  String get tQAddOption => 'विकल्प जोड़ें';

  @override
  String get tQSectionBasics => 'प्रश्न का विवरण';

  @override
  String get tQSectionScoring => 'अंक और स्पष्टीकरण';

  @override
  String get tQCorrectAnswer => 'सही उत्तर';

  @override
  String get tQAccepted => 'स्वीकार्य उत्तर';

  @override
  String get tQAcceptedHint =>
      'उत्तरों को ; से अलग करें (उदाहरण: मुंबई; Mumbai)। अक्षर का प्रकार और अतिरिक्त जगह अनदेखी।';

  @override
  String get tQMarks => 'अंक';

  @override
  String get tQNegative => 'नकारात्मक अंक';

  @override
  String get tQNegativeHint =>
      'परीक्षा में नकारात्मक अंकन होने पर गलत उत्तर पर कटते हैं';

  @override
  String get tQExplanation => 'व्याख्या';

  @override
  String get tQExplanationHint => 'उत्तर समीक्षा में छात्रों को दिखती है';

  @override
  String tQMarksShort(String marks, String neg) {
    return '$marks अंक, −$neg';
  }

  @override
  String tQAcceptedShort(String list) {
    return 'स्वीकार्य: $list';
  }

  @override
  String get tQVersionNote =>
      'अगर यह प्रश्न किसी परीक्षा में इस्तेमाल हो चुका है, तो सहेजने पर नया संस्करण बनेगा और पुराने परिणामों के लिए पुराना रहेगा।';

  @override
  String get tQErrText => 'प्रश्न लिखें';

  @override
  String get tQErrTf => 'सही उत्तर के रूप में सही या गलत चुनें';

  @override
  String get tQErrAccepted => 'कम से कम एक स्वीकार्य उत्तर जोड़ें';

  @override
  String get tQErrMcq => 'ठीक एक सही विकल्प चुनें';

  @override
  String get tQErrMulti => 'कम से कम एक सही विकल्प चुनें';

  @override
  String get tQErrOptions => 'कम से कम दो विकल्प जोड़ें';

  @override
  String get tQErrMarks => 'अंक 0 से अधिक होने चाहिए';

  @override
  String get tQErrNegative => 'नकारात्मक अंक अंकों से अधिक नहीं हो सकते';

  @override
  String get tQSolutionImage => 'हल की फ़ोटो';

  @override
  String get tQSolutionImageHint =>
      'हल किए गए सवाल की फ़ोटो (जैसे कागज़ पर हल किया गया गणित)। JPG, PNG या WebP, 5 MB तक। उत्तर समीक्षा में छात्रों को दिखेगी।';

  @override
  String get tQRemoveImage => 'फ़ोटो हटाएँ';

  @override
  String get tIOpen => 'Excel से आयात करें';

  @override
  String get tITitle => 'Excel से प्रश्न आयात करें';

  @override
  String get tIIntro =>
      'टेम्पलेट डाउनलोड करें, हर पंक्ति में एक प्रश्न भरें और यहाँ अपलोड करें। सही पंक्तियाँ आयात होंगी; गलत पंक्तियाँ सुधारने के लिए दिखेंगी।';

  @override
  String get tITemplate => 'टेम्पलेट डाउनलोड करें';

  @override
  String get tIFile => 'Excel फ़ाइल (.xlsx)';

  @override
  String get tIRun => 'प्रश्न आयात करें';

  @override
  String tISummary(String imported) {
    return '$imported प्रश्न आयात हुए।';
  }

  @override
  String tISummaryErrors(String imported, String count) {
    return '$imported प्रश्न आयात हुए। $count पंक्तियाँ सुधारनी हैं।';
  }

  @override
  String get tIDownload => 'त्रुटि रिपोर्ट डाउनलोड करें';

  @override
  String get tIRow => 'पंक्ति';

  @override
  String get tIField => 'कॉलम';

  @override
  String get tIProblem => 'समस्या';

  @override
  String get tStArchived => 'संग्रहीत';

  @override
  String get tClose => 'बंद करें';

  @override
  String get tExams => 'परीक्षाएँ';

  @override
  String get tExNew => 'नई परीक्षा';

  @override
  String get tExPickCourse => 'परीक्षाएँ देखने के लिए कोर्स चुनें';

  @override
  String get tExFinalResults => 'अंतिम परिणाम';

  @override
  String get tExEmpty => 'अभी कोई परीक्षा नहीं';

  @override
  String get tExAttempts => 'प्रयास';

  @override
  String get tExResults => 'परिणाम';

  @override
  String get tExNoFinal => 'अभी किसी ने अंकित परीक्षा नहीं दी है';

  @override
  String get tExWeighted => 'भारित कुल';

  @override
  String get tExResult => 'परिणाम';

  @override
  String get tExNewTitle => 'नई परीक्षा';

  @override
  String get tExUntitled => 'बिना नाम की परीक्षा';

  @override
  String get tExSaveDraft => 'ड्राफ़्ट सहेजें';

  @override
  String get tExPublish => 'परीक्षा प्रकाशित करें';

  @override
  String get tExSaved => 'परीक्षा सहेजी गई';

  @override
  String get tExPublished =>
      'परीक्षा प्रकाशित हुई। चुने गए बैच के छात्रों को सूचित किया गया।';

  @override
  String get tExProblems => 'प्रकाशित करने से पहले इन्हें ठीक करें:';

  @override
  String get tExSaveFirst =>
      'बदलाव सहेजे नहीं गए हैं। दोबारा जाँचने के लिए ड्राफ़्ट सहेजें।';

  @override
  String get tExLockedNote =>
      'यह परीक्षा प्रकाशित है। बदलने के लिए नई परीक्षा बनाएँ।';

  @override
  String get tExTitle => 'परीक्षा का नाम';

  @override
  String get tExScope => 'दायरा';

  @override
  String get tExScopeLabel => 'प्रश्न कहाँ से';

  @override
  String get tExScopeModule => 'एक मॉड्यूल';

  @override
  String get tExScopeModules => 'कई मॉड्यूल';

  @override
  String get tExScopeCourse => 'पूरा कोर्स';

  @override
  String get tExMode => 'प्रकार';

  @override
  String get tExModeMock => 'मॉक (समय सीमा, अंक गिने जाते हैं)';

  @override
  String get tExModePractice => 'अभ्यास (कोई समय नहीं, अंक नहीं गिने जाते)';

  @override
  String get tExMockHint =>
      'समय खत्म होने पर अपने-आप सबमिट, उत्तीर्ण %, प्रयास सीमा; परिणाम सबमिट के बाद।';

  @override
  String get tExPracticeHint =>
      'कोई समय नहीं, उत्तर तुरंत दिखते हैं, असीमित प्रयास, अंतिम परिणाम में नहीं गिना जाता।';

  @override
  String get tExQuestions => 'प्रश्न';

  @override
  String get tExSelection => 'प्रश्न कैसे चुने जाएँ';

  @override
  String get tExSelRandom => 'हर छात्र के लिए यादृच्छिक';

  @override
  String get tExSelManual => 'मैं चुनूँगा';

  @override
  String tExAvailable(String easy, String medium, String hard) {
    return 'उपलब्ध: $easy आसान, $medium मध्यम, $hard कठिन';
  }

  @override
  String get tExTotalMarks => 'कुल अंक';

  @override
  String get tExCategory => 'श्रेणी और भार';

  @override
  String get tExCategoryLabel => 'श्रेणी';

  @override
  String get tExCatUnit1 => 'यूनिट टेस्ट 1';

  @override
  String get tExCatUnit2 => 'यूनिट टेस्ट 2';

  @override
  String get tExCatFinal => 'अंतिम परीक्षा';

  @override
  String get tExCatPractice => 'अभ्यास';

  @override
  String get tExWeightage => 'भार %';

  @override
  String get tExWeightHint =>
      'अंतिम परीक्षा प्रकाशित करने से पहले कोर्स की अंकित परीक्षाओं का भार 100% होना चाहिए।';

  @override
  String get tExPracticeWeight =>
      'अभ्यास टेस्ट अंतिम परिणाम में नहीं गिने जाते।';

  @override
  String get tExBatches => 'बैच';

  @override
  String get tExBatchesHint => 'सभी बैच को देने के लिए कुछ भी न चुनें।';

  @override
  String get tExOptions => 'विकल्प';

  @override
  String get tExTimeLimit => 'समय सीमा (मिनट)';

  @override
  String get tExPassing => 'उत्तीर्ण %';

  @override
  String get tExAttemptLimit => 'प्रयास सीमा';

  @override
  String get tExAttemptsHint => 'असीमित के लिए खाली छोड़ें';

  @override
  String get tExStartsAt => 'खुलने का समय';

  @override
  String get tExEndsAt => 'अंतिम तिथि';

  @override
  String get tExStartsHint =>
      'इस समय से पहले विद्यार्थी परीक्षा शुरू नहीं कर सकते।';

  @override
  String get tExEndsHint =>
      'यह केवल अंतिम तिथि है, ताला नहीं। इसके बाद भी विद्यार्थी परीक्षा दे सकते हैं और उसे \"देर से\" चिह्नित किया जाता है। पूरी तरह रोकने के लिए परीक्षा अनपब्लिश करें।';

  @override
  String get tExNegative => 'नकारात्मक अंकन लागू करें';

  @override
  String get tExShuffleQ => 'प्रश्नों का क्रम बदलें';

  @override
  String get tExShuffleO => 'विकल्पों का क्रम बदलें';

  @override
  String get tExAllowLateOff =>
      'अंतिम तिथि के बाद कोई यह परीक्षा शुरू नहीं कर सकेगा। जिन्होंने नहीं दी, उनके लिए फाइनल परीक्षा नहीं खुलेगी, इसलिए सोच-समझकर चुनें।';

  @override
  String get tExAfterDue => 'अंतिम तिथि के बाद';

  @override
  String get tExLateYes =>
      'विद्यार्थी फिर भी परीक्षा दे सकते हैं (\"देर से\" दिखेगा)';

  @override
  String get tExLateNo => 'परीक्षा बंद (कोई शुरू नहीं कर सकता)';

  @override
  String tRsTitle(String exam) {
    return 'परिणाम: $exam';
  }

  @override
  String get tRsSubtitle =>
      'हर छात्र का सबसे अच्छा प्रयास। बराबर अंक होने पर पहले सबमिट करने वाला आगे।';

  @override
  String get tRsEmpty => 'अभी कोई सबमिट किया गया प्रयास नहीं';

  @override
  String get tRsRank => 'रैंक';

  @override
  String get tRsMarks => 'अंक';

  @override
  String get tRsLate => 'देर से';

  @override
  String get tExMobile => 'मोबाइल नंबर';

  @override
  String get tExDate => 'तारीख';

  @override
  String get tStApproved => 'स्वीकृत';

  @override
  String get tStRejected => 'अस्वीकृत';

  @override
  String tDHello(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get tDNewCourse => 'नया कोर्स';

  @override
  String get tDScheduleClass => 'लाइव क्लास तय करें';

  @override
  String get tDShortcuts => 'शॉर्टकट';

  @override
  String get tDShortcutQuestions => 'प्रश्न जोड़ें';

  @override
  String get tDShortcutExam => 'टेस्ट बनाएँ';

  @override
  String get tDShortcutAttendance => 'हाज़िरी देखें';

  @override
  String get tDShortcutProfile => 'सार्वजनिक प्रोफ़ाइल बदलें';

  @override
  String get tDSetupTitle => 'शुरुआत करें';

  @override
  String get tDSetupSubtitle =>
      'बस दो आसान कदम, फिर विद्यार्थी आपको ढूँढ पाएँगे।';

  @override
  String tDSetupProgress(String done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get tDSetupDone => 'पूरा';

  @override
  String get tDSetupProfile => 'अपनी सार्वजनिक प्रोफ़ाइल बनाएँ';

  @override
  String get tDSetupProfileHint =>
      'छोटा परिचय और अपने विषय लिखें। विद्यार्थियों को यही सबसे पहले दिखता है।';

  @override
  String get tDSetupCourse => 'अपना पहला कोर्स प्रकाशित करें';

  @override
  String get tDSetupCourseHint =>
      'कोर्स में पाठ जोड़ें और प्रकाशित करें, ताकि विद्यार्थी उसे ढूँढ सकें और दाखिला ले सकें।';

  @override
  String get tStOpen => 'खुला';

  @override
  String get tStAnswered => 'उत्तर दिया';

  @override
  String get tDbEditReply => 'उत्तर बदलें';

  @override
  String get tDbAttachment => 'संलग्न फ़ाइल';

  @override
  String get tRqStartDemo => 'डेमो शुरू करें';

  @override
  String get tRqMarkDone => 'पूरा हुआ';

  @override
  String tRqRejectDemoTitle(String name) {
    return '$name का डेमो अनुरोध अस्वीकार करें';
  }

  @override
  String tRqRejectEnrollTitle(String name) {
    return '$name का नामांकन अस्वीकार करें';
  }

  @override
  String get tRqRejectDemoIntro =>
      'अनुरोध बंद हो जाएगा। आप फिर भी छात्र से संपर्क कर सकते हैं।';

  @override
  String get tRqReject => 'अस्वीकार करें';

  @override
  String get tRqReason => 'कारण';

  @override
  String get tRqReasonHint => 'छात्र को यह कारण दिखेगा।';

  @override
  String get tStScheduled => 'निर्धारित';

  @override
  String get tStCompleted => 'पूर्ण';

  @override
  String get tStPending => 'लंबित';

  @override
  String get tSearchHint => 'नाम या मोबाइल';
}

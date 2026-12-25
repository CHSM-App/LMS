import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'LMS'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Learn from teachers you trust'**
  String get appTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginIntro.
  ///
  /// In en, this message translates to:
  /// **'Use your mobile number. We\'ll send you a one-time password.'**
  String get loginIntro;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to the Terms and Privacy Policy.'**
  String get loginTerms;

  /// No description provided for @legalTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTermsLink;

  /// No description provided for @legalPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyLink;

  /// No description provided for @loginStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String loginStep(int n, int total);

  /// No description provided for @loginStepMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get loginStepMobile;

  /// No description provided for @loginStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get loginStepVerify;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit mobile number'**
  String get mobileHint;

  /// No description provided for @invalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get invalidMobile;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to {mobile}.'**
  String otpSentTo(String mobile);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @verifyLogin.
  ///
  /// In en, this message translates to:
  /// **'Verify and log in'**
  String get verifyLogin;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {s}s'**
  String resendIn(int s);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @adminWebOnly.
  ///
  /// In en, this message translates to:
  /// **'Admin tools are on the website. Log in there to manage teachers.'**
  String get adminWebOnly;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @changeMobile.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get changeMobile;

  /// No description provided for @newMobile.
  ///
  /// In en, this message translates to:
  /// **'New mobile number'**
  String get newMobile;

  /// No description provided for @mobileChanged.
  ///
  /// In en, this message translates to:
  /// **'Mobile number changed'**
  String get mobileChanged;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'This removes your name, mobile number, email and photo. Your teacher keeps exam and attendance records as \"Deleted user\". This can\'t be undone.'**
  String get deleteAccountIntro;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleted;

  /// No description provided for @tRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tRequests;

  /// No description provided for @tStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get tStudents;

  /// No description provided for @tClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get tClasses;

  /// No description provided for @tDoubts.
  ///
  /// In en, this message translates to:
  /// **'Doubts'**
  String get tDoubts;

  /// No description provided for @tDemoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Demo requests waiting'**
  String get tDemoWaiting;

  /// No description provided for @tEnrollWaiting.
  ///
  /// In en, this message translates to:
  /// **'Students waiting to enroll'**
  String get tEnrollWaiting;

  /// No description provided for @tOpenDoubts.
  ///
  /// In en, this message translates to:
  /// **'Open doubts'**
  String get tOpenDoubts;

  /// No description provided for @tActiveStudents.
  ///
  /// In en, this message translates to:
  /// **'Active students'**
  String get tActiveStudents;

  /// No description provided for @tToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s live classes'**
  String get tToday;

  /// No description provided for @tNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No live classes'**
  String get tNoClasses;

  /// No description provided for @tClassesOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Schedule classes on the website; they appear here.'**
  String get tClassesOnWeb;

  /// No description provided for @tDemoTab.
  ///
  /// In en, this message translates to:
  /// **'Live demos'**
  String get tDemoTab;

  /// No description provided for @tEnrollTab.
  ///
  /// In en, this message translates to:
  /// **'Enrollments'**
  String get tEnrollTab;

  /// No description provided for @tNoDemos.
  ///
  /// In en, this message translates to:
  /// **'No demo requests'**
  String get tNoDemos;

  /// No description provided for @tNoEnrollments.
  ///
  /// In en, this message translates to:
  /// **'No students waiting'**
  String get tNoEnrollments;

  /// No description provided for @tNoStudents.
  ///
  /// In en, this message translates to:
  /// **'No students yet'**
  String get tNoStudents;

  /// No description provided for @tNoDoubts.
  ///
  /// In en, this message translates to:
  /// **'No open doubts'**
  String get tNoDoubts;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get reschedule;

  /// No description provided for @sendWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send link on WhatsApp'**
  String get sendWhatsApp;

  /// No description provided for @waSent.
  ///
  /// In en, this message translates to:
  /// **'Link sent ✓'**
  String get waSent;

  /// No description provided for @waNotSent.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp message not sent'**
  String get waNotSent;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @approveStudent.
  ///
  /// In en, this message translates to:
  /// **'Approve student'**
  String get approveStudent;

  /// No description provided for @approveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {name}'**
  String approveTitle(String name);

  /// No description provided for @approvedMsg.
  ///
  /// In en, this message translates to:
  /// **'Student approved'**
  String get approvedMsg;

  /// No description provided for @batch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batch;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endDate;

  /// No description provided for @needBatch.
  ///
  /// In en, this message translates to:
  /// **'Choose a batch'**
  String get needBatch;

  /// No description provided for @needDates.
  ///
  /// In en, this message translates to:
  /// **'Choose the start and end dates'**
  String get needDates;

  /// No description provided for @dateOrder.
  ///
  /// In en, this message translates to:
  /// **'End date must be on or after start date'**
  String get dateOrder;

  /// No description provided for @needWhen.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and time'**
  String get needWhen;

  /// No description provided for @minReason.
  ///
  /// In en, this message translates to:
  /// **'Write at least 5 characters'**
  String get minReason;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @accessUntil.
  ///
  /// In en, this message translates to:
  /// **'Access until {date}'**
  String accessUntil(String date);

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @markAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Mark all present'**
  String get markAllPresent;

  /// No description provided for @presentCount.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} present'**
  String presentCount(int present, int total);

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save attendance'**
  String get saveAttendance;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String replyTo(String name);

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get yourReply;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @replySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent'**
  String get replySent;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @sHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get sHome;

  /// No description provided for @sExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get sExams;

  /// No description provided for @sClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get sClasses;

  /// No description provided for @sDoubts.
  ///
  /// In en, this message translates to:
  /// **'Doubts'**
  String get sDoubts;

  /// No description provided for @sMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get sMore;

  /// No description provided for @sNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get sNextUp;

  /// No description provided for @sContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get sContinue;

  /// No description provided for @sMyCourses.
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get sMyCourses;

  /// No description provided for @sNoCourses.
  ///
  /// In en, this message translates to:
  /// **'You\'re not enrolled in any course yet.'**
  String get sNoCourses;

  /// No description provided for @sBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse courses'**
  String get sBrowse;

  /// No description provided for @sUntil.
  ///
  /// In en, this message translates to:
  /// **'Access until {date}'**
  String sUntil(String date);

  /// No description provided for @sReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your teacher\'s account is inactive. You can still open lessons you completed.'**
  String get sReadOnly;

  /// No description provided for @sUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming live classes'**
  String get sUpcoming;

  /// No description provided for @sNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming live classes'**
  String get sNoUpcoming;

  /// No description provided for @sRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests you sent'**
  String get sRequests;

  /// No description provided for @sLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get sLessons;

  /// No description provided for @sMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as complete'**
  String get sMarkComplete;

  /// No description provided for @sCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sCompleted;

  /// No description provided for @sOpenNotes.
  ///
  /// In en, this message translates to:
  /// **'Open notes'**
  String get sOpenNotes;

  /// No description provided for @sOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get sOpenLink;

  /// No description provided for @sWatchOnSite.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get sWatchOnSite;

  /// No description provided for @sNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet'**
  String get sNoLessons;

  /// No description provided for @sLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get sLocked;

  /// No description provided for @sDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get sDownload;

  /// No description provided for @sDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get sDownloaded;

  /// No description provided for @sDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {pct}%'**
  String sDownloading(String pct);

  /// No description provided for @sPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get sPaused;

  /// No description provided for @sQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting…'**
  String get sQueued;

  /// No description provided for @sWaitingWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi'**
  String get sWaitingWifi;

  /// No description provided for @sNotEnoughSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough space. Free up {mb} MB'**
  String sNotEnoughSpace(String mb);

  /// No description provided for @sDeviceLimit.
  ///
  /// In en, this message translates to:
  /// **'Downloads are allowed on 2 devices. Remove one in Profile → Downloads.'**
  String get sDeviceLimit;

  /// No description provided for @sDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Try again.'**
  String get sDownloadFailed;

  /// No description provided for @sLicenseExpired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to keep watching offline'**
  String get sLicenseExpired;

  /// No description provided for @sRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed: {title} ({reason})'**
  String sRemoved(String title, String reason);

  /// No description provided for @sReasonSubscription.
  ///
  /// In en, this message translates to:
  /// **'subscription ended'**
  String get sReasonSubscription;

  /// No description provided for @sReasonTeacher.
  ///
  /// In en, this message translates to:
  /// **'teacher inactive'**
  String get sReasonTeacher;

  /// No description provided for @sReasonPaused.
  ///
  /// In en, this message translates to:
  /// **'access paused'**
  String get sReasonPaused;

  /// No description provided for @sReasonDevice.
  ///
  /// In en, this message translates to:
  /// **'device removed'**
  String get sReasonDevice;

  /// No description provided for @sReasonOther.
  ///
  /// In en, this message translates to:
  /// **'no longer available'**
  String get sReasonOther;

  /// No description provided for @sDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get sDownloads;

  /// No description provided for @sNoDownloads.
  ///
  /// In en, this message translates to:
  /// **'No downloaded videos'**
  String get sNoDownloads;

  /// No description provided for @sStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'Using {size} on this phone'**
  String sStorageUsed(String size);

  /// No description provided for @sWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only'**
  String get sWifiOnly;

  /// No description provided for @sDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get sDeleteAll;

  /// No description provided for @sDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get sDelete;

  /// No description provided for @sPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get sPause;

  /// No description provided for @sResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get sResume;

  /// No description provided for @sExpires.
  ///
  /// In en, this message translates to:
  /// **'Watch offline until {date}'**
  String sExpires(String date);

  /// No description provided for @sDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices with downloads'**
  String get sDevices;

  /// No description provided for @sRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get sRemove;

  /// No description provided for @sThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get sThisDevice;

  /// No description provided for @sChooseCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get sChooseCourse;

  /// No description provided for @sStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get sStart;

  /// No description provided for @sResumeExam.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get sResumeExam;

  /// No description provided for @sFinalLocked.
  ///
  /// In en, this message translates to:
  /// **'Finish all Unit Tests to unlock the Final Exam.'**
  String get sFinalLocked;

  /// No description provided for @sNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'No attempts left'**
  String get sNoAttempts;

  /// No description provided for @sAttemptsLeft.
  ///
  /// In en, this message translates to:
  /// **'Attempts left: {n}'**
  String sAttemptsLeft(String n);

  /// No description provided for @sBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {pct}%'**
  String sBest(String pct);

  /// No description provided for @sViewResult.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get sViewResult;

  /// No description provided for @sNoExams.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get sNoExams;

  /// No description provided for @sSearchExams.
  ///
  /// In en, this message translates to:
  /// **'Search exams'**
  String get sSearchExams;

  /// No description provided for @sExamsTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get sExamsTodo;

  /// No description provided for @sExamsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get sExamsDone;

  /// No description provided for @sExamsLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get sExamsLocked;

  /// No description provided for @sQuestionN.
  ///
  /// In en, this message translates to:
  /// **'Question {n}'**
  String sQuestionN(String n);

  /// No description provided for @sYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get sYourAnswer;

  /// No description provided for @sAnswered.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} answered'**
  String sAnswered(String n, int total);

  /// No description provided for @sSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get sSaving;

  /// No description provided for @sSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get sSaved;

  /// No description provided for @sOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — answers will sync'**
  String get sOffline;

  /// No description provided for @sSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit exam'**
  String get sSubmit;

  /// No description provided for @sSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit the exam?'**
  String get sSubmitTitle;

  /// No description provided for @sSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'You answered {n} of {total} questions. You can\'t change answers after submitting.'**
  String sSubmitBody(String n, int total);

  /// No description provided for @sKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep answering'**
  String get sKeepGoing;

  /// No description provided for @sSubmitNow.
  ///
  /// In en, this message translates to:
  /// **'Submit now'**
  String get sSubmitNow;

  /// No description provided for @sLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the exam?'**
  String get sLeaveTitle;

  /// No description provided for @sLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The timer keeps running even if you leave. Submit now to finish, or stay and keep answering.'**
  String get sLeaveBody;

  /// No description provided for @sStay.
  ///
  /// In en, this message translates to:
  /// **'Stay in the exam'**
  String get sStay;

  /// No description provided for @sSubmitAndLeave.
  ///
  /// In en, this message translates to:
  /// **'Submit and leave'**
  String get sSubmitAndLeave;

  /// No description provided for @sCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get sCorrect;

  /// No description provided for @sWrong.
  ///
  /// In en, this message translates to:
  /// **'Not correct'**
  String get sWrong;

  /// No description provided for @sTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left {time}'**
  String sTimeLeft(String time);

  /// No description provided for @sResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get sResult;

  /// No description provided for @sRank.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {of}'**
  String sRank(String rank, String of);

  /// No description provided for @sPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get sPassed;

  /// No description provided for @sFailed.
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get sFailed;

  /// No description provided for @sAuto.
  ///
  /// In en, this message translates to:
  /// **'Submitted automatically when time ran out'**
  String get sAuto;

  /// No description provided for @sReview.
  ///
  /// In en, this message translates to:
  /// **'Answer review'**
  String get sReview;

  /// No description provided for @sSolutionImage.
  ///
  /// In en, this message translates to:
  /// **'Solution image'**
  String get sSolutionImage;

  /// No description provided for @sCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get sCorrectAnswer;

  /// No description provided for @sNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get sNotAnswered;

  /// No description provided for @sAskDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask a doubt'**
  String get sAskDoubt;

  /// No description provided for @sQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get sQuestion;

  /// No description provided for @sSendToTeacher.
  ///
  /// In en, this message translates to:
  /// **'Send to teacher'**
  String get sSendToTeacher;

  /// No description provided for @sDoubtSent.
  ///
  /// In en, this message translates to:
  /// **'Doubt sent to your teacher'**
  String get sDoubtSent;

  /// No description provided for @sNoDoubts.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t asked any doubts yet'**
  String get sNoDoubts;

  /// No description provided for @sWaitingReply.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the teacher\'s reply'**
  String get sWaitingReply;

  /// No description provided for @sProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get sProgress;

  /// No description provided for @sLessonsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons completed'**
  String sLessonsDone(String done, int total);

  /// No description provided for @sAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance: {pct}% ({attended} of {held} classes)'**
  String sAttendance(String pct, String attended, String held);

  /// No description provided for @sProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get sProfile;

  /// No description provided for @sName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sName;

  /// No description provided for @sEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get sEducation;

  /// No description provided for @sClass.
  ///
  /// In en, this message translates to:
  /// **'Class / standard'**
  String get sClass;

  /// No description provided for @sCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get sCity;

  /// No description provided for @sEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get sEmail;

  /// No description provided for @sLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get sLanguage;

  /// No description provided for @sNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get sNotifications;

  /// No description provided for @sNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get sNoNotifications;

  /// No description provided for @sMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get sMarkAllRead;

  /// No description provided for @sLiveClasses.
  ///
  /// In en, this message translates to:
  /// **'Live classes'**
  String get sLiveClasses;

  /// No description provided for @sOptional.
  ///
  /// In en, this message translates to:
  /// **'{label} (optional)'**
  String sOptional(String label);

  /// No description provided for @pCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get pCourses;

  /// No description provided for @pSearch.
  ///
  /// In en, this message translates to:
  /// **'Search courses'**
  String get pSearch;

  /// No description provided for @pNoResults.
  ///
  /// In en, this message translates to:
  /// **'No courses match your search'**
  String get pNoResults;

  /// No description provided for @pNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different word, or clear the search to see every course.'**
  String get pNoResultsHint;

  /// No description provided for @pClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get pClearSearch;

  /// No description provided for @pAll.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get pAll;

  /// No description provided for @pAllLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get pAllLanguages;

  /// No description provided for @pFreeDemo.
  ///
  /// In en, this message translates to:
  /// **'Free live demo'**
  String get pFreeDemo;

  /// No description provided for @pAbout.
  ///
  /// In en, this message translates to:
  /// **'About this course'**
  String get pAbout;

  /// No description provided for @pSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get pSeeAll;

  /// No description provided for @sLatestExam.
  ///
  /// In en, this message translates to:
  /// **'Latest exam'**
  String get sLatestExam;

  /// No description provided for @sExamNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get sExamNotStarted;

  /// No description provided for @sExamInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get sExamInProgress;

  /// No description provided for @sExamCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sExamCompleted;

  /// No description provided for @sExamClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get sExamClosed;

  /// No description provided for @sExamNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Not open yet'**
  String get sExamNotOpen;

  /// No description provided for @sAllExams.
  ///
  /// In en, this message translates to:
  /// **'All exams'**
  String get sAllExams;

  /// No description provided for @sAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes ({n})'**
  String sAllClasses(int n);

  /// No description provided for @sLiveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get sLiveNow;

  /// No description provided for @sDiscover.
  ///
  /// In en, this message translates to:
  /// **'Explore courses'**
  String get sDiscover;

  /// No description provided for @onbTitle1.
  ///
  /// In en, this message translates to:
  /// **'Learn from teachers you trust'**
  String get onbTitle1;

  /// No description provided for @onbBody1.
  ///
  /// In en, this message translates to:
  /// **'Live classes, recorded lessons and notes from your own teacher, in the language you like.'**
  String get onbBody1;

  /// No description provided for @onbTitle2.
  ///
  /// In en, this message translates to:
  /// **'Practise and test yourself'**
  String get onbTitle2;

  /// No description provided for @onbBody2.
  ///
  /// In en, this message translates to:
  /// **'Unit tests and final exams with instant results, your rank and a review of every answer.'**
  String get onbBody2;

  /// No description provided for @onbTitle3.
  ///
  /// In en, this message translates to:
  /// **'Keep learning, even offline'**
  String get onbTitle3;

  /// No description provided for @onbBody3.
  ///
  /// In en, this message translates to:
  /// **'Download lessons on Wi-Fi and watch without internet. Your progress syncs when you are back online.'**
  String get onbBody3;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @sYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get sYourAccount;

  /// No description provided for @tNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get tNeedsAttention;

  /// No description provided for @pDemoBadge.
  ///
  /// In en, this message translates to:
  /// **'Free demo'**
  String get pDemoBadge;

  /// No description provided for @pResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String pResultCount(int count);

  /// No description provided for @pLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get pLangEn;

  /// No description provided for @pLangMr.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get pLangMr;

  /// No description provided for @pLangHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get pLangHi;

  /// No description provided for @pBy.
  ///
  /// In en, this message translates to:
  /// **'by {teacher}'**
  String pBy(String teacher);

  /// No description provided for @pDemoVideos.
  ///
  /// In en, this message translates to:
  /// **'Demo videos'**
  String get pDemoVideos;

  /// No description provided for @pWatchDemo.
  ///
  /// In en, this message translates to:
  /// **'Watch free demo'**
  String get pWatchDemo;

  /// No description provided for @pIncludes.
  ///
  /// In en, this message translates to:
  /// **'This course includes'**
  String get pIncludes;

  /// No description provided for @pReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get pReadMore;

  /// No description provided for @pReadLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get pReadLess;

  /// No description provided for @pStatDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get pStatDuration;

  /// No description provided for @pStatSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get pStatSubjects;

  /// No description provided for @pStatModules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get pStatModules;

  /// No description provided for @pStatBatches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get pStatBatches;

  /// No description provided for @pIncSubjects.
  ///
  /// In en, this message translates to:
  /// **'{s} subjects · {m} modules'**
  String pIncSubjects(int s, int m);

  /// No description provided for @pIncBatches.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 batch to choose from} other{{n} batches to choose from}}'**
  String pIncBatches(int n);

  /// No description provided for @pIncDemo.
  ///
  /// In en, this message translates to:
  /// **'Free demo videos to try first'**
  String get pIncDemo;

  /// No description provided for @pIncDoubts.
  ///
  /// In en, this message translates to:
  /// **'Ask your teacher doubts any time'**
  String get pIncDoubts;

  /// No description provided for @pCurriculum.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll learn'**
  String get pCurriculum;

  /// No description provided for @pBatches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get pBatches;

  /// No description provided for @pRequestDemo.
  ///
  /// In en, this message translates to:
  /// **'Request a live demo'**
  String get pRequestDemo;

  /// No description provided for @pEnroll.
  ///
  /// In en, this message translates to:
  /// **'Enroll now'**
  String get pEnroll;

  /// No description provided for @pEnrolledBadge.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get pEnrolledBadge;

  /// No description provided for @pRequestedBadge.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get pRequestedBadge;

  /// No description provided for @pEnrolledNote.
  ///
  /// In en, this message translates to:
  /// **'You\'re enrolled in this course.'**
  String get pEnrolledNote;

  /// No description provided for @pGoToCourse.
  ///
  /// In en, this message translates to:
  /// **'Go to course'**
  String get pGoToCourse;

  /// No description provided for @pPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get pPendingTitle;

  /// No description provided for @pPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {teacher} to approve. You\'ll be notified.'**
  String pPendingNote(String teacher);

  /// No description provided for @pRejectedNote.
  ///
  /// In en, this message translates to:
  /// **'Your last request was declined: {reason}'**
  String pRejectedNote(String reason);

  /// No description provided for @pRejectedNoReason.
  ///
  /// In en, this message translates to:
  /// **'Your last request was declined.'**
  String get pRejectedNoReason;

  /// No description provided for @pEnrollAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new request'**
  String get pEnrollAgain;

  /// No description provided for @pBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'The teacher has not allowed enrollment for you in this course.'**
  String get pBlockedNote;

  /// No description provided for @pDemoSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The teacher will message you with the demo time.'**
  String get pDemoSent;

  /// No description provided for @pPreferredTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred time'**
  String get pPreferredTime;

  /// No description provided for @pMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get pMessage;

  /// No description provided for @pAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms and Privacy Policy'**
  String get pAcceptTerms;

  /// No description provided for @pWhatsAppOk.
  ///
  /// In en, this message translates to:
  /// **'Send me class links on WhatsApp'**
  String get pWhatsAppOk;

  /// No description provided for @pNeedTerms.
  ///
  /// In en, this message translates to:
  /// **'Accept the Terms and Privacy Policy to continue'**
  String get pNeedTerms;

  /// No description provided for @pContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pContinue;

  /// No description provided for @pCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your student account'**
  String get pCreateAccount;

  /// No description provided for @pHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get pHaveAccount;

  /// No description provided for @pNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get pNewHere;

  /// No description provided for @pEnrollSend.
  ///
  /// In en, this message translates to:
  /// **'Send enrollment request'**
  String get pEnrollSend;

  /// No description provided for @pEnrollSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You\'ll be notified when {teacher} approves it.'**
  String pEnrollSent(String teacher);

  /// No description provided for @pLoginToEnroll.
  ///
  /// In en, this message translates to:
  /// **'Log in or create an account to enroll.'**
  String get pLoginToEnroll;

  /// No description provided for @pOpenVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get pOpenVideo;

  /// No description provided for @pCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get pCreate;

  /// No description provided for @sWatchOffline.
  ///
  /// In en, this message translates to:
  /// **'Watch offline'**
  String get sWatchOffline;

  /// No description provided for @sNeedCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get sNeedCourse;

  /// No description provided for @sDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Live demo request'**
  String get sDemoTitle;

  /// No description provided for @sVideoDone.
  ///
  /// In en, this message translates to:
  /// **'Video finished'**
  String get sVideoDone;

  /// No description provided for @sSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sSave;

  /// No description provided for @sLiveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get sLiveUpcoming;

  /// No description provided for @sLiveEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get sLiveEnded;

  /// No description provided for @sLiveRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get sLiveRecorded;

  /// No description provided for @sLiveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get sLiveCancelled;

  /// No description provided for @sLiveJoin.
  ///
  /// In en, this message translates to:
  /// **'Join class'**
  String get sLiveJoin;

  /// No description provided for @sLiveRecordingSoon.
  ///
  /// In en, this message translates to:
  /// **'Recording coming soon'**
  String get sLiveRecordingSoon;

  /// No description provided for @sLiveStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts {when}'**
  String sLiveStartsAt(String when);

  /// No description provided for @sLiveCancelledText.
  ///
  /// In en, this message translates to:
  /// **'This class was cancelled.'**
  String get sLiveCancelledText;

  /// No description provided for @sLiveJoinOpens.
  ///
  /// In en, this message translates to:
  /// **'The Join button appears 10 minutes before the class.'**
  String get sLiveJoinOpens;

  /// No description provided for @sLiveJoinSoon.
  ///
  /// In en, this message translates to:
  /// **'Join opens 10 min before'**
  String get sLiveJoinSoon;

  /// No description provided for @tAddMeetLink.
  ///
  /// In en, this message translates to:
  /// **'Add Meet link'**
  String get tAddMeetLink;

  /// No description provided for @tGenerateLink.
  ///
  /// In en, this message translates to:
  /// **'Generate link'**
  String get tGenerateLink;

  /// No description provided for @tMeetLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Google Meet link'**
  String get tMeetLinkLabel;

  /// No description provided for @tMeetLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Open meet.google.com, create a meeting and paste its link here.'**
  String get tMeetLinkHint;

  /// No description provided for @tSaveLink.
  ///
  /// In en, this message translates to:
  /// **'Save link'**
  String get tSaveLink;

  /// No description provided for @sLiveWaitingForLink.
  ///
  /// In en, this message translates to:
  /// **'The teacher will share the link soon'**
  String get sLiveWaitingForLink;

  /// No description provided for @sLiveUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled yet'**
  String get sLiveUnscheduled;

  /// No description provided for @sLiveScheduleSoon.
  ///
  /// In en, this message translates to:
  /// **'Schedule coming soon'**
  String get sLiveScheduleSoon;

  /// No description provided for @tLiveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Live schedule'**
  String get tLiveSchedule;

  /// No description provided for @tLiveScheduleIntro.
  ///
  /// In en, this message translates to:
  /// **'Set the date of each live lesson for this batch. Leave a lesson empty to set it later.'**
  String get tLiveScheduleIntro;

  /// No description provided for @tLiveScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'This course has no live lessons yet'**
  String get tLiveScheduleEmpty;

  /// No description provided for @tLiveScheduleSave.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get tLiveScheduleSave;

  /// No description provided for @tLiveScheduleNothing.
  ///
  /// In en, this message translates to:
  /// **'Fill a date for at least one lesson'**
  String get tLiveScheduleNothing;

  /// No description provided for @tSetDate.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get tSetDate;

  /// No description provided for @tChooseCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get tChooseCourse;

  /// No description provided for @tChooseBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get tChooseBatch;

  /// No description provided for @tOpenSchedule.
  ///
  /// In en, this message translates to:
  /// **'Open schedule'**
  String get tOpenSchedule;

  /// No description provided for @tAddLiveClass.
  ///
  /// In en, this message translates to:
  /// **'Add live class'**
  String get tAddLiveClass;

  /// No description provided for @tEditLiveClass.
  ///
  /// In en, this message translates to:
  /// **'Edit live class'**
  String get tEditLiveClass;

  /// No description provided for @tAllBatches.
  ///
  /// In en, this message translates to:
  /// **'All batches'**
  String get tAllBatches;

  /// No description provided for @tAllCourses.
  ///
  /// In en, this message translates to:
  /// **'All courses'**
  String get tAllCourses;

  /// No description provided for @tAllDates.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get tAllDates;

  /// No description provided for @tTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get tTopic;

  /// No description provided for @tWhen.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get tWhen;

  /// No description provided for @tDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get tDuration;

  /// No description provided for @tSaveClass.
  ///
  /// In en, this message translates to:
  /// **'Save class'**
  String get tSaveClass;

  /// No description provided for @tCancelClass.
  ///
  /// In en, this message translates to:
  /// **'Cancel class'**
  String get tCancelClass;

  /// No description provided for @tCancelClassAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this class? Students will see it as cancelled.'**
  String get tCancelClassAsk;

  /// No description provided for @tKeepClass.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get tKeepClass;

  /// No description provided for @tEditClass.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tEditClass;

  /// No description provided for @tPickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date and time'**
  String get tPickDateTime;

  /// No description provided for @tClassSaved.
  ///
  /// In en, this message translates to:
  /// **'Class saved'**
  String get tClassSaved;

  /// No description provided for @tClassCancelled.
  ///
  /// In en, this message translates to:
  /// **'Class cancelled'**
  String get tClassCancelled;

  /// No description provided for @tDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 to 600 minutes'**
  String get tDurationInvalid;

  /// No description provided for @pushOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushOpen;

  /// No description provided for @liveMic.
  ///
  /// In en, this message translates to:
  /// **'Mic'**
  String get liveMic;

  /// No description provided for @liveCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get liveCamera;

  /// No description provided for @liveShareScreen.
  ///
  /// In en, this message translates to:
  /// **'Share screen'**
  String get liveShareScreen;

  /// No description provided for @liveStopShare.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get liveStopShare;

  /// No description provided for @liveChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get liveChat;

  /// No description provided for @liveLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get liveLeave;

  /// No description provided for @liveEndClass.
  ///
  /// In en, this message translates to:
  /// **'End class'**
  String get liveEndClass;

  /// No description provided for @liveBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get liveBack;

  /// No description provided for @liveConnecting.
  ///
  /// In en, this message translates to:
  /// **'Joining the class…'**
  String get liveConnecting;

  /// No description provided for @liveRoomFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join the class. Please try again.'**
  String get liveRoomFailed;

  /// No description provided for @liveChatHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get liveChatHint;

  /// No description provided for @liveSharingNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your screen'**
  String get liveSharingNoticeTitle;

  /// No description provided for @liveSharingNoticeText.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the class can see your screen.'**
  String get liveSharingNoticeText;

  /// No description provided for @tStartClass.
  ///
  /// In en, this message translates to:
  /// **'Start class'**
  String get tStartClass;

  /// No description provided for @liveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveBadge;

  /// No description provided for @liveYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get liveYou;

  /// No description provided for @liveFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get liveFlip;

  /// No description provided for @liveParticipants.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 participant} other{{n} participants}}'**
  String liveParticipants(int n);

  /// No description provided for @fFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get fFilters;

  /// No description provided for @fReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get fReset;

  /// No description provided for @fShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show results ({n})'**
  String fShowResults(String n);

  /// No description provided for @fTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get fTeacher;

  /// No description provided for @pMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get pMore;

  /// No description provided for @mSecLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get mSecLearning;

  /// No description provided for @mSecSettings.
  ///
  /// In en, this message translates to:
  /// **'Help & settings'**
  String get mSecSettings;

  /// No description provided for @mViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get mViewProfile;

  /// No description provided for @mLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get mLogoutTitle;

  /// No description provided for @mLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your mobile number and an OTP to log in again.'**
  String get mLogoutBody;

  /// No description provided for @pfEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get pfEdit;

  /// No description provided for @sAgoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get sAgoNow;

  /// No description provided for @sAgoMin.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String sAgoMin(int n);

  /// No description provided for @sAgoHour.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String sAgoHour(int n);

  /// No description provided for @sAgoDay.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String sAgoDay(int n);

  /// No description provided for @sTabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get sTabUpcoming;

  /// No description provided for @sTabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get sTabPast;

  /// No description provided for @sNoPast.
  ///
  /// In en, this message translates to:
  /// **'No past classes in the last 90 days'**
  String get sNoPast;

  /// No description provided for @sPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get sPresent;

  /// No description provided for @sAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get sAbsent;

  /// No description provided for @sWatchRecording.
  ///
  /// In en, this message translates to:
  /// **'Watch recording'**
  String get sWatchRecording;

  /// No description provided for @tEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get tEnrolled;

  /// No description provided for @tCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tCalendar;

  /// No description provided for @tManage.
  ///
  /// In en, this message translates to:
  /// **'Manage access'**
  String get tManage;

  /// No description provided for @tAccessOn.
  ///
  /// In en, this message translates to:
  /// **'Access is on'**
  String get tAccessOn;

  /// No description provided for @tAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Turn access off to pause the student without removing them.'**
  String get tAccessHint;

  /// No description provided for @tNoClassesMonth.
  ///
  /// In en, this message translates to:
  /// **'No classes with attendance this month.'**
  String get tNoClassesMonth;

  /// No description provided for @tSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get tSave;

  /// No description provided for @tPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get tPrograms;

  /// No description provided for @tAddProgram.
  ///
  /// In en, this message translates to:
  /// **'Add program'**
  String get tAddProgram;

  /// No description provided for @tEditProgram.
  ///
  /// In en, this message translates to:
  /// **'Edit program'**
  String get tEditProgram;

  /// No description provided for @tProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tProgramTitle;

  /// No description provided for @tNoPrograms.
  ///
  /// In en, this message translates to:
  /// **'No programs yet'**
  String get tNoPrograms;

  /// No description provided for @tEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tEdit;

  /// No description provided for @tDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tDelete;

  /// No description provided for @tDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this? This can\'t be undone.'**
  String get tDeleteAsk;

  /// No description provided for @tCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get tCourse;

  /// No description provided for @tOptional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get tOptional;

  /// No description provided for @tMoreMenu.
  ///
  /// In en, this message translates to:
  /// **'Teaching tools'**
  String get tMoreMenu;

  /// No description provided for @tProfile.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get tProfile;

  /// No description provided for @tProfileSub.
  ///
  /// In en, this message translates to:
  /// **'What students see on your public page.'**
  String get tProfileSub;

  /// No description provided for @tAboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get tAboutYou;

  /// No description provided for @tName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tName;

  /// No description provided for @tEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get tEmail;

  /// No description provided for @tSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects you teach'**
  String get tSubjects;

  /// No description provided for @tSubjectsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Maths, Science'**
  String get tSubjectsHint;

  /// No description provided for @tExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience in years'**
  String get tExperience;

  /// No description provided for @tQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get tQualification;

  /// No description provided for @tTeachLangs.
  ///
  /// In en, this message translates to:
  /// **'Teaching languages'**
  String get tTeachLangs;

  /// No description provided for @tTeachLangsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Marathi, English'**
  String get tTeachLangsHint;

  /// No description provided for @tBio.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get tBio;

  /// No description provided for @tYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get tYourPhoto;

  /// No description provided for @tChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get tChoosePhoto;

  /// No description provided for @tPublicPage.
  ///
  /// In en, this message translates to:
  /// **'Public page'**
  String get tPublicPage;

  /// No description provided for @tSlug.
  ///
  /// In en, this message translates to:
  /// **'Profile address'**
  String get tSlug;

  /// No description provided for @tSlugHint.
  ///
  /// In en, this message translates to:
  /// **'Lowercase letters, numbers and dashes, for example suresh-patil'**
  String get tSlugHint;

  /// No description provided for @tIntroVideo.
  ///
  /// In en, this message translates to:
  /// **'Intro video link'**
  String get tIntroVideo;

  /// No description provided for @tWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get tWebsite;

  /// No description provided for @tYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get tYoutube;

  /// No description provided for @tFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get tFacebook;

  /// No description provided for @tInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get tInstagram;

  /// No description provided for @tLinkedin.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn'**
  String get tLinkedin;

  /// No description provided for @tCourseFees.
  ///
  /// In en, this message translates to:
  /// **'Course fees'**
  String get tCourseFees;

  /// No description provided for @tFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the course page. No payment happens on this site.'**
  String get tFeeHint;

  /// No description provided for @tFeePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'For example: ₹3000 / year'**
  String get tFeePlaceholder;

  /// No description provided for @tSaveFees.
  ///
  /// In en, this message translates to:
  /// **'Save fees'**
  String get tSaveFees;

  /// No description provided for @tNoCoursesFee.
  ///
  /// In en, this message translates to:
  /// **'Create a course first to set its fee.'**
  String get tNoCoursesFee;

  /// No description provided for @tSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get tSaveChanges;

  /// No description provided for @tUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Try again.'**
  String get tUploadFailed;

  /// No description provided for @tViewPublic.
  ///
  /// In en, this message translates to:
  /// **'View public page'**
  String get tViewPublic;

  /// No description provided for @tCNew.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get tCNew;

  /// No description provided for @tCSearch.
  ///
  /// In en, this message translates to:
  /// **'Search courses'**
  String get tCSearch;

  /// No description provided for @tCFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tCFilterAll;

  /// No description provided for @tCNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No courses match your search.'**
  String get tCNoMatch;

  /// No description provided for @tCStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total courses'**
  String get tCStatTotal;

  /// No description provided for @tCStatPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get tCStatPublished;

  /// No description provided for @tCStatDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get tCStatDrafts;

  /// No description provided for @tCStatLessons.
  ///
  /// In en, this message translates to:
  /// **'Total lessons'**
  String get tCStatLessons;

  /// No description provided for @tCCreateDraft.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get tCCreateDraft;

  /// No description provided for @tCTitle.
  ///
  /// In en, this message translates to:
  /// **'Course title'**
  String get tCTitle;

  /// No description provided for @tCSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get tCSubject;

  /// No description provided for @tCLanguage.
  ///
  /// In en, this message translates to:
  /// **'Teaching language'**
  String get tCLanguage;

  /// No description provided for @tCDescription.
  ///
  /// In en, this message translates to:
  /// **'Full description'**
  String get tCDescription;

  /// No description provided for @tCLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get tCLessons;

  /// No description provided for @tCEmpty.
  ///
  /// In en, this message translates to:
  /// **'No courses yet. Create your first course to get started.'**
  String get tCEmpty;

  /// No description provided for @tCLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get tCLangEn;

  /// No description provided for @tCLangMr.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get tCLangMr;

  /// No description provided for @tCLangHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get tCLangHi;

  /// No description provided for @tCLangOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get tCLangOther;

  /// No description provided for @tCBasics.
  ///
  /// In en, this message translates to:
  /// **'Course details'**
  String get tCBasics;

  /// No description provided for @tCDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tCDuration;

  /// No description provided for @tCDurationHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 10 months'**
  String get tCDurationHint;

  /// No description provided for @tCFee.
  ///
  /// In en, this message translates to:
  /// **'Fee (shown only)'**
  String get tCFee;

  /// No description provided for @tCFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the course page. No payment happens on this site.'**
  String get tCFeeHint;

  /// No description provided for @tCThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get tCThumbnail;

  /// No description provided for @tCThumbnailUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload thumbnail'**
  String get tCThumbnailUpload;

  /// No description provided for @tCThumbnailHint.
  ///
  /// In en, this message translates to:
  /// **'16:9 image, at least 1280×720, up to 5 MB. Without one, a cover with the course name is made for you.'**
  String get tCThumbnailHint;

  /// No description provided for @tCDemoVideos.
  ///
  /// In en, this message translates to:
  /// **'Demo videos'**
  String get tCDemoVideos;

  /// No description provided for @tCDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo video 1 is required, demo video 2 is optional. Anyone can watch them without logging in.'**
  String get tCDemoHint;

  /// No description provided for @tCDemo1.
  ///
  /// In en, this message translates to:
  /// **'Demo video 1'**
  String get tCDemo1;

  /// No description provided for @tCDemo2.
  ///
  /// In en, this message translates to:
  /// **'Demo video 2'**
  String get tCDemo2;

  /// No description provided for @tCPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish course'**
  String get tCPublish;

  /// No description provided for @tCUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Move back to draft'**
  String get tCUnpublish;

  /// No description provided for @tCPublished.
  ///
  /// In en, this message translates to:
  /// **'Course published'**
  String get tCPublished;

  /// No description provided for @tCUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Course moved back to draft'**
  String get tCUnpublished;

  /// No description provided for @tCLiveNote.
  ///
  /// In en, this message translates to:
  /// **'This course is live on the public site.'**
  String get tCLiveNote;

  /// No description provided for @tCNotReady.
  ///
  /// In en, this message translates to:
  /// **'Finish these before publishing:'**
  String get tCNotReady;

  /// No description provided for @tCMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a course title'**
  String get tCMissingTitle;

  /// No description provided for @tCMissingDescription.
  ///
  /// In en, this message translates to:
  /// **'Write a description'**
  String get tCMissingDescription;

  /// No description provided for @tCMissingDemo.
  ///
  /// In en, this message translates to:
  /// **'Add demo video 1'**
  String get tCMissingDemo;

  /// No description provided for @tCMissingContent.
  ///
  /// In en, this message translates to:
  /// **'Add at least one lesson in the curriculum'**
  String get tCMissingContent;

  /// No description provided for @tCTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tCTabDetails;

  /// No description provided for @tCTabCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get tCTabCurriculum;

  /// No description provided for @tCTabBatches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get tCTabBatches;

  /// No description provided for @tCDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate course'**
  String get tCDuplicate;

  /// No description provided for @tCDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'A new draft is made with the same modules and lessons. Live lessons are copied without dates or recordings. Batches, students and exams are not copied.'**
  String get tCDuplicateBody;

  /// No description provided for @tCDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Course copied'**
  String get tCDuplicated;

  /// No description provided for @tBIntro.
  ///
  /// In en, this message translates to:
  /// **'Batches group students by timing. Every batch sees the same lessons; live classes and exams can target one batch.'**
  String get tBIntro;

  /// No description provided for @tBAdd.
  ///
  /// In en, this message translates to:
  /// **'Add batch'**
  String get tBAdd;

  /// No description provided for @tBEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String tBEdit(String name);

  /// No description provided for @tBSave.
  ///
  /// In en, this message translates to:
  /// **'Save batch'**
  String get tBSave;

  /// No description provided for @tBName.
  ///
  /// In en, this message translates to:
  /// **'Batch name'**
  String get tBName;

  /// No description provided for @tBNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Morning batch'**
  String get tBNameHint;

  /// No description provided for @tBTiming.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get tBTiming;

  /// No description provided for @tBTimingHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Mon–Fri 7–8 am'**
  String get tBTimingHint;

  /// No description provided for @tBMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum students'**
  String get tBMax;

  /// No description provided for @tBEmpty.
  ///
  /// In en, this message translates to:
  /// **'No batches yet'**
  String get tBEmpty;

  /// No description provided for @tBLiveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Live schedule'**
  String get tBLiveSchedule;

  /// No description provided for @tStDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get tStDraft;

  /// No description provided for @tStPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get tStPublished;

  /// No description provided for @tStActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tStActive;

  /// No description provided for @tStClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tStClosed;

  /// No description provided for @tVSource.
  ///
  /// In en, this message translates to:
  /// **'Video source'**
  String get tVSource;

  /// No description provided for @tVChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose how to add the video'**
  String get tVChoose;

  /// No description provided for @tVUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload an MP4 file'**
  String get tVUpload;

  /// No description provided for @tVLink.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get tVLink;

  /// No description provided for @tVChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose an MP4 file'**
  String get tVChooseFile;

  /// No description provided for @tVUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 500 MB. If the connection drops, the upload continues from where it stopped.'**
  String get tVUploadHint;

  /// No description provided for @tVInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid {name} link'**
  String tVInvalid(String name);

  /// No description provided for @tVOnlyMp4.
  ///
  /// In en, this message translates to:
  /// **'Only MP4 videos can be uploaded'**
  String get tVOnlyMp4;

  /// No description provided for @tVTooBig.
  ///
  /// In en, this message translates to:
  /// **'Videos can be up to 500 MB. Use a YouTube, Vimeo or Bunny link for longer videos.'**
  String get tVTooBig;

  /// No description provided for @tVUploaded.
  ///
  /// In en, this message translates to:
  /// **'Video uploaded'**
  String get tVUploaded;

  /// No description provided for @tCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get tCourses;

  /// No description provided for @tStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tStatus;

  /// No description provided for @tKAddSubject.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get tKAddSubject;

  /// No description provided for @tKEditSubject.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get tKEditSubject;

  /// No description provided for @tKAddModule.
  ///
  /// In en, this message translates to:
  /// **'Add module'**
  String get tKAddModule;

  /// No description provided for @tKEditModule.
  ///
  /// In en, this message translates to:
  /// **'Edit module'**
  String get tKEditModule;

  /// No description provided for @tKAddLesson.
  ///
  /// In en, this message translates to:
  /// **'Add lesson'**
  String get tKAddLesson;

  /// No description provided for @tKEditLesson.
  ///
  /// In en, this message translates to:
  /// **'Edit lesson'**
  String get tKEditLesson;

  /// No description provided for @tKDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tKDescription;

  /// No description provided for @tKLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson title'**
  String get tKLessonTitle;

  /// No description provided for @tKType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get tKType;

  /// No description provided for @tKTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get tKTypeVideo;

  /// No description provided for @tKTypePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF notes'**
  String get tKTypePdf;

  /// No description provided for @tKTypeLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get tKTypeLink;

  /// No description provided for @tKTypeLive.
  ///
  /// In en, this message translates to:
  /// **'Live class'**
  String get tKTypeLive;

  /// No description provided for @tKPdfFile.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get tKPdfFile;

  /// No description provided for @tKPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 20 MB'**
  String get tKPdfHint;

  /// No description provided for @tKPdfReady.
  ///
  /// In en, this message translates to:
  /// **'PDF uploaded'**
  String get tKPdfReady;

  /// No description provided for @tKLinkUrl.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get tKLinkUrl;

  /// No description provided for @tKFreePreview.
  ///
  /// In en, this message translates to:
  /// **'Free preview (anyone can open it)'**
  String get tKFreePreview;

  /// No description provided for @tKFree.
  ///
  /// In en, this message translates to:
  /// **'Free preview'**
  String get tKFree;

  /// No description provided for @tKNeedVideo.
  ///
  /// In en, this message translates to:
  /// **'Add the video first'**
  String get tKNeedVideo;

  /// No description provided for @tKNeedPdf.
  ///
  /// In en, this message translates to:
  /// **'Upload the PDF first'**
  String get tKNeedPdf;

  /// No description provided for @tKEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get tKEmpty;

  /// No description provided for @tKEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a module, then add lessons to it.'**
  String get tKEmptyBody;

  /// No description provided for @tKModules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get tKModules;

  /// No description provided for @tKDefaultSubject.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get tKDefaultSubject;

  /// No description provided for @tKMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move {name} up'**
  String tKMoveUp(String name);

  /// No description provided for @tKMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move {name} down'**
  String tKMoveDown(String name);

  /// No description provided for @tKName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tKName;

  /// No description provided for @tKDateOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to set the date for each batch later'**
  String get tKDateOptionalHint;

  /// No description provided for @tKNeedDateForBatch.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time for this batch'**
  String get tKNeedDateForBatch;

  /// No description provided for @tKAddBatch.
  ///
  /// In en, this message translates to:
  /// **'Add batch'**
  String get tKAddBatch;

  /// No description provided for @tKAddBatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule {title} for a batch'**
  String tKAddBatchTitle(String title);

  /// No description provided for @tKDeleteLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String tKDeleteLiveTitle(String title);

  /// No description provided for @tKDeleteLiveBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the lesson for every batch: {batches}.'**
  String tKDeleteLiveBody(String batches);

  /// No description provided for @tKAddRecording.
  ///
  /// In en, this message translates to:
  /// **'Add recording'**
  String get tKAddRecording;

  /// No description provided for @tKRemoveRecording.
  ///
  /// In en, this message translates to:
  /// **'Remove recording'**
  String get tKRemoveRecording;

  /// No description provided for @tKRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get tKRecording;

  /// No description provided for @tKStageUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tKStageUpcoming;

  /// No description provided for @tKStageLive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get tKStageLive;

  /// No description provided for @tKStageEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get tKStageEnded;

  /// No description provided for @tKStageRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get tKStageRecorded;

  /// No description provided for @tKStageCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tKStageCancelled;

  /// No description provided for @tKStageUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled yet'**
  String get tKStageUnscheduled;

  /// No description provided for @tKMeetHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Paste a link, or press Generate link. You can also generate it later from Live classes.'**
  String get tKMeetHint;

  /// No description provided for @tKGenerateNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'(fill the date first)'**
  String get tKGenerateNeedsDate;

  /// No description provided for @tQBank.
  ///
  /// In en, this message translates to:
  /// **'Question bank'**
  String get tQBank;

  /// No description provided for @tQAdd.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get tQAdd;

  /// No description provided for @tQEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get tQEdit;

  /// No description provided for @tQSave.
  ///
  /// In en, this message translates to:
  /// **'Save question'**
  String get tQSave;

  /// No description provided for @tQSaved.
  ///
  /// In en, this message translates to:
  /// **'Question saved'**
  String get tQSaved;

  /// No description provided for @tQArchivedMsg.
  ///
  /// In en, this message translates to:
  /// **'Question archived (it was already used in an exam)'**
  String get tQArchivedMsg;

  /// No description provided for @tQDeletedMsg.
  ///
  /// In en, this message translates to:
  /// **'Question deleted'**
  String get tQDeletedMsg;

  /// No description provided for @tQChooseCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get tQChooseCourse;

  /// No description provided for @tQChooseModule.
  ///
  /// In en, this message translates to:
  /// **'Choose a module'**
  String get tQChooseModule;

  /// No description provided for @tQModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get tQModule;

  /// No description provided for @tQPickModule.
  ///
  /// In en, this message translates to:
  /// **'Choose a course and module to see its question bank'**
  String get tQPickModule;

  /// No description provided for @tQEmpty.
  ///
  /// In en, this message translates to:
  /// **'No questions in this module yet'**
  String get tQEmpty;

  /// No description provided for @tQType.
  ///
  /// In en, this message translates to:
  /// **'Question type'**
  String get tQType;

  /// No description provided for @tQDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get tQDifficulty;

  /// No description provided for @tQQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get tQQuestion;

  /// No description provided for @tQTypeMcq.
  ///
  /// In en, this message translates to:
  /// **'MCQ'**
  String get tQTypeMcq;

  /// No description provided for @tQTypeTf.
  ///
  /// In en, this message translates to:
  /// **'True / False'**
  String get tQTypeTf;

  /// No description provided for @tQTypeFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get tQTypeFill;

  /// No description provided for @tQTypeMulti.
  ///
  /// In en, this message translates to:
  /// **'Multiple correct'**
  String get tQTypeMulti;

  /// No description provided for @tQEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get tQEasy;

  /// No description provided for @tQMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tQMedium;

  /// No description provided for @tQHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get tQHard;

  /// No description provided for @tQOptionsMcq.
  ///
  /// In en, this message translates to:
  /// **'Options (tick the one correct answer)'**
  String get tQOptionsMcq;

  /// No description provided for @tQOptionsMulti.
  ///
  /// In en, this message translates to:
  /// **'Options (tick every correct answer)'**
  String get tQOptionsMulti;

  /// No description provided for @tQOption.
  ///
  /// In en, this message translates to:
  /// **'Option {letter}'**
  String tQOption(String letter);

  /// No description provided for @tQCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get tQCorrect;

  /// No description provided for @tQAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get tQAddOption;

  /// No description provided for @tQSectionBasics.
  ///
  /// In en, this message translates to:
  /// **'Question details'**
  String get tQSectionBasics;

  /// No description provided for @tQSectionScoring.
  ///
  /// In en, this message translates to:
  /// **'Marks and solution'**
  String get tQSectionScoring;

  /// No description provided for @tQCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get tQCorrectAnswer;

  /// No description provided for @tQAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted answers'**
  String get tQAccepted;

  /// No description provided for @tQAcceptedHint.
  ///
  /// In en, this message translates to:
  /// **'Separate answers with ; (for example: Mumbai; Bombay). Case and extra spaces are ignored.'**
  String get tQAcceptedHint;

  /// No description provided for @tQMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get tQMarks;

  /// No description provided for @tQNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative marks'**
  String get tQNegative;

  /// No description provided for @tQNegativeHint.
  ///
  /// In en, this message translates to:
  /// **'Taken off for a wrong answer when the exam uses negative marking'**
  String get tQNegativeHint;

  /// No description provided for @tQExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get tQExplanation;

  /// No description provided for @tQExplanationHint.
  ///
  /// In en, this message translates to:
  /// **'Shown to students in the answer review'**
  String get tQExplanationHint;

  /// No description provided for @tQMarksShort.
  ///
  /// In en, this message translates to:
  /// **'{marks} marks, −{neg}'**
  String tQMarksShort(String marks, String neg);

  /// No description provided for @tQAcceptedShort.
  ///
  /// In en, this message translates to:
  /// **'Accepted: {list}'**
  String tQAcceptedShort(String list);

  /// No description provided for @tQVersionNote.
  ///
  /// In en, this message translates to:
  /// **'If this question was already used in an exam, saving creates a new version and keeps the old one for past results.'**
  String get tQVersionNote;

  /// No description provided for @tQErrText.
  ///
  /// In en, this message translates to:
  /// **'Write the question'**
  String get tQErrText;

  /// No description provided for @tQErrTf.
  ///
  /// In en, this message translates to:
  /// **'Choose True or False as the correct answer'**
  String get tQErrTf;

  /// No description provided for @tQErrAccepted.
  ///
  /// In en, this message translates to:
  /// **'Add at least one accepted answer'**
  String get tQErrAccepted;

  /// No description provided for @tQErrMcq.
  ///
  /// In en, this message translates to:
  /// **'Tick exactly one correct option'**
  String get tQErrMcq;

  /// No description provided for @tQErrMulti.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one correct option'**
  String get tQErrMulti;

  /// No description provided for @tQErrOptions.
  ///
  /// In en, this message translates to:
  /// **'Add at least two options'**
  String get tQErrOptions;

  /// No description provided for @tQErrMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks must be more than 0'**
  String get tQErrMarks;

  /// No description provided for @tQErrNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative marks cannot be more than marks'**
  String get tQErrNegative;

  /// No description provided for @tQSolutionImage.
  ///
  /// In en, this message translates to:
  /// **'Solution image'**
  String get tQSolutionImage;

  /// No description provided for @tQSolutionImageHint.
  ///
  /// In en, this message translates to:
  /// **'Photo of the worked solution, e.g. a sum solved on paper. JPG, PNG or WebP, up to 5 MB. Shown to students in the answer review.'**
  String get tQSolutionImageHint;

  /// No description provided for @tQRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get tQRemoveImage;

  /// No description provided for @tIOpen.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel'**
  String get tIOpen;

  /// No description provided for @tITitle.
  ///
  /// In en, this message translates to:
  /// **'Import questions from Excel'**
  String get tITitle;

  /// No description provided for @tIIntro.
  ///
  /// In en, this message translates to:
  /// **'Download the template, fill one question per row, then upload it here. Valid rows are imported; rows with problems are listed so you can fix them.'**
  String get tIIntro;

  /// No description provided for @tITemplate.
  ///
  /// In en, this message translates to:
  /// **'Download template'**
  String get tITemplate;

  /// No description provided for @tIFile.
  ///
  /// In en, this message translates to:
  /// **'Excel file (.xlsx)'**
  String get tIFile;

  /// No description provided for @tIRun.
  ///
  /// In en, this message translates to:
  /// **'Import questions'**
  String get tIRun;

  /// No description provided for @tISummary.
  ///
  /// In en, this message translates to:
  /// **'{imported} questions imported.'**
  String tISummary(String imported);

  /// No description provided for @tISummaryErrors.
  ///
  /// In en, this message translates to:
  /// **'{imported} questions imported. {count} rows need fixing.'**
  String tISummaryErrors(String imported, String count);

  /// No description provided for @tIDownload.
  ///
  /// In en, this message translates to:
  /// **'Download error report'**
  String get tIDownload;

  /// No description provided for @tIRow.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get tIRow;

  /// No description provided for @tIField.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get tIField;

  /// No description provided for @tIProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get tIProblem;

  /// No description provided for @tStArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get tStArchived;

  /// No description provided for @tClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tClose;

  /// No description provided for @tExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get tExams;

  /// No description provided for @tExNew.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get tExNew;

  /// No description provided for @tExPickCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course to see its exams'**
  String get tExPickCourse;

  /// No description provided for @tExFinalResults.
  ///
  /// In en, this message translates to:
  /// **'Final results'**
  String get tExFinalResults;

  /// No description provided for @tExEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get tExEmpty;

  /// No description provided for @tExAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get tExAttempts;

  /// No description provided for @tExResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get tExResults;

  /// No description provided for @tExNoFinal.
  ///
  /// In en, this message translates to:
  /// **'No students have taken a graded exam yet'**
  String get tExNoFinal;

  /// No description provided for @tExWeighted.
  ///
  /// In en, this message translates to:
  /// **'Weighted total'**
  String get tExWeighted;

  /// No description provided for @tExResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get tExResult;

  /// No description provided for @tExNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get tExNewTitle;

  /// No description provided for @tExUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled exam'**
  String get tExUntitled;

  /// No description provided for @tExSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get tExSaveDraft;

  /// No description provided for @tExPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish exam'**
  String get tExPublish;

  /// No description provided for @tExSaved.
  ///
  /// In en, this message translates to:
  /// **'Exam saved'**
  String get tExSaved;

  /// No description provided for @tExPublished.
  ///
  /// In en, this message translates to:
  /// **'Exam published. Students in the chosen batches were notified.'**
  String get tExPublished;

  /// No description provided for @tExProblems.
  ///
  /// In en, this message translates to:
  /// **'Fix these before publishing:'**
  String get tExProblems;

  /// No description provided for @tExSaveFirst.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Save the draft to check it again.'**
  String get tExSaveFirst;

  /// No description provided for @tExLockedNote.
  ///
  /// In en, this message translates to:
  /// **'This exam is published. Create a new exam to change it.'**
  String get tExLockedNote;

  /// No description provided for @tExTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam title'**
  String get tExTitle;

  /// No description provided for @tExScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get tExScope;

  /// No description provided for @tExScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Questions come from'**
  String get tExScopeLabel;

  /// No description provided for @tExScopeModule.
  ///
  /// In en, this message translates to:
  /// **'One module'**
  String get tExScopeModule;

  /// No description provided for @tExScopeModules.
  ///
  /// In en, this message translates to:
  /// **'Several modules'**
  String get tExScopeModules;

  /// No description provided for @tExScopeCourse.
  ///
  /// In en, this message translates to:
  /// **'The whole course'**
  String get tExScopeCourse;

  /// No description provided for @tExMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get tExMode;

  /// No description provided for @tExModeMock.
  ///
  /// In en, this message translates to:
  /// **'Mock (timed, counted)'**
  String get tExModeMock;

  /// No description provided for @tExModePractice.
  ///
  /// In en, this message translates to:
  /// **'Practice (no timer, not counted)'**
  String get tExModePractice;

  /// No description provided for @tExMockHint.
  ///
  /// In en, this message translates to:
  /// **'Timer with auto-submit, passing %, attempt limit; results after submit.'**
  String get tExMockHint;

  /// No description provided for @tExPracticeHint.
  ///
  /// In en, this message translates to:
  /// **'No timer, answers shown straight away, unlimited attempts, not counted in the final result.'**
  String get tExPracticeHint;

  /// No description provided for @tExQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get tExQuestions;

  /// No description provided for @tExSelection.
  ///
  /// In en, this message translates to:
  /// **'How questions are chosen'**
  String get tExSelection;

  /// No description provided for @tExSelRandom.
  ///
  /// In en, this message translates to:
  /// **'Random for each student'**
  String get tExSelRandom;

  /// No description provided for @tExSelManual.
  ///
  /// In en, this message translates to:
  /// **'I\'ll choose them'**
  String get tExSelManual;

  /// No description provided for @tExAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available: {easy} easy, {medium} medium, {hard} hard'**
  String tExAvailable(String easy, String medium, String hard);

  /// No description provided for @tExTotalMarks.
  ///
  /// In en, this message translates to:
  /// **'Total marks'**
  String get tExTotalMarks;

  /// No description provided for @tExCategory.
  ///
  /// In en, this message translates to:
  /// **'Category and weightage'**
  String get tExCategory;

  /// No description provided for @tExCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get tExCategoryLabel;

  /// No description provided for @tExCatUnit1.
  ///
  /// In en, this message translates to:
  /// **'Unit Test 1'**
  String get tExCatUnit1;

  /// No description provided for @tExCatUnit2.
  ///
  /// In en, this message translates to:
  /// **'Unit Test 2'**
  String get tExCatUnit2;

  /// No description provided for @tExCatFinal.
  ///
  /// In en, this message translates to:
  /// **'Final Exam'**
  String get tExCatFinal;

  /// No description provided for @tExCatPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tExCatPractice;

  /// No description provided for @tExWeightage.
  ///
  /// In en, this message translates to:
  /// **'Weightage %'**
  String get tExWeightage;

  /// No description provided for @tExWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Graded exams of a course must add up to 100% before the Final Exam is published.'**
  String get tExWeightHint;

  /// No description provided for @tExPracticeWeight.
  ///
  /// In en, this message translates to:
  /// **'Practice tests don\'t count toward the final result.'**
  String get tExPracticeWeight;

  /// No description provided for @tExBatches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get tExBatches;

  /// No description provided for @tExBatchesHint.
  ///
  /// In en, this message translates to:
  /// **'Leave all unticked to give this exam to every batch.'**
  String get tExBatchesHint;

  /// No description provided for @tExOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get tExOptions;

  /// No description provided for @tExTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time limit (minutes)'**
  String get tExTimeLimit;

  /// No description provided for @tExPassing.
  ///
  /// In en, this message translates to:
  /// **'Passing %'**
  String get tExPassing;

  /// No description provided for @tExAttemptLimit.
  ///
  /// In en, this message translates to:
  /// **'Attempt limit'**
  String get tExAttemptLimit;

  /// No description provided for @tExAttemptsHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for unlimited'**
  String get tExAttemptsHint;

  /// No description provided for @tExStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at'**
  String get tExStartsAt;

  /// No description provided for @tExEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tExEndsAt;

  /// No description provided for @tExStartsHint.
  ///
  /// In en, this message translates to:
  /// **'Students cannot start the exam before this time.'**
  String get tExStartsHint;

  /// No description provided for @tExEndsHint.
  ///
  /// In en, this message translates to:
  /// **'A due date, not a lock. After it students can still take the exam and it is marked Late. To stop it completely, unpublish the exam.'**
  String get tExEndsHint;

  /// No description provided for @tExNegative.
  ///
  /// In en, this message translates to:
  /// **'Use negative marking'**
  String get tExNegative;

  /// No description provided for @tExShuffleQ.
  ///
  /// In en, this message translates to:
  /// **'Shuffle question order'**
  String get tExShuffleQ;

  /// No description provided for @tExShuffleO.
  ///
  /// In en, this message translates to:
  /// **'Shuffle option order'**
  String get tExShuffleO;

  /// No description provided for @tExAllowLateOff.
  ///
  /// In en, this message translates to:
  /// **'After the Due date nobody can start this exam. Students who did not take it will not unlock the Final Exam, so use this carefully.'**
  String get tExAllowLateOff;

  /// No description provided for @tExAfterDue.
  ///
  /// In en, this message translates to:
  /// **'After the due date'**
  String get tExAfterDue;

  /// No description provided for @tExLateYes.
  ///
  /// In en, this message translates to:
  /// **'Students can still take the exam (shown as Late)'**
  String get tExLateYes;

  /// No description provided for @tExLateNo.
  ///
  /// In en, this message translates to:
  /// **'Exam is closed (nobody can start it)'**
  String get tExLateNo;

  /// No description provided for @tRsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results: {exam}'**
  String tRsTitle(String exam);

  /// No description provided for @tRsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best attempt per student. Equal marks rank the earlier submission first.'**
  String get tRsSubtitle;

  /// No description provided for @tRsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No submitted attempts yet'**
  String get tRsEmpty;

  /// No description provided for @tRsRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get tRsRank;

  /// No description provided for @tRsMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get tRsMarks;

  /// No description provided for @tRsLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get tRsLate;

  /// No description provided for @tExMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get tExMobile;

  /// No description provided for @tExDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tExDate;

  /// No description provided for @tStApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get tStApproved;

  /// No description provided for @tStRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tStRejected;

  /// No description provided for @tDHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String tDHello(String name);

  /// No description provided for @tDNewCourse.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get tDNewCourse;

  /// No description provided for @tDScheduleClass.
  ///
  /// In en, this message translates to:
  /// **'Schedule live class'**
  String get tDScheduleClass;

  /// No description provided for @tDShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get tDShortcuts;

  /// No description provided for @tDShortcutQuestions.
  ///
  /// In en, this message translates to:
  /// **'Add questions'**
  String get tDShortcutQuestions;

  /// No description provided for @tDShortcutExam.
  ///
  /// In en, this message translates to:
  /// **'Create a test'**
  String get tDShortcutExam;

  /// No description provided for @tDShortcutAttendance.
  ///
  /// In en, this message translates to:
  /// **'Check attendance'**
  String get tDShortcutAttendance;

  /// No description provided for @tDShortcutProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit public profile'**
  String get tDShortcutProfile;

  /// No description provided for @tDSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get tDSetupTitle;

  /// No description provided for @tDSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Two quick steps and students can find you.'**
  String get tDSetupSubtitle;

  /// No description provided for @tDSetupProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String tDSetupProgress(String done, int total);

  /// No description provided for @tDSetupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tDSetupDone;

  /// No description provided for @tDSetupProfile.
  ///
  /// In en, this message translates to:
  /// **'Set up your public profile'**
  String get tDSetupProfile;

  /// No description provided for @tDSetupProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Add a short bio and your subjects. This is what students see first.'**
  String get tDSetupProfileHint;

  /// No description provided for @tDSetupCourse.
  ///
  /// In en, this message translates to:
  /// **'Publish your first course'**
  String get tDSetupCourse;

  /// No description provided for @tDSetupCourseHint.
  ///
  /// In en, this message translates to:
  /// **'Add lessons to your course, then publish it so students can find and join it.'**
  String get tDSetupCourseHint;

  /// No description provided for @tStOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tStOpen;

  /// No description provided for @tStAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get tStAnswered;

  /// No description provided for @tDbEditReply.
  ///
  /// In en, this message translates to:
  /// **'Edit reply'**
  String get tDbEditReply;

  /// No description provided for @tDbAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get tDbAttachment;

  /// No description provided for @tRqStartDemo.
  ///
  /// In en, this message translates to:
  /// **'Start demo'**
  String get tRqStartDemo;

  /// No description provided for @tRqMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get tRqMarkDone;

  /// No description provided for @tRqRejectDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject demo request from {name}'**
  String tRqRejectDemoTitle(String name);

  /// No description provided for @tRqRejectEnrollTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject enrollment of {name}'**
  String tRqRejectEnrollTitle(String name);

  /// No description provided for @tRqRejectDemoIntro.
  ///
  /// In en, this message translates to:
  /// **'The request is closed. You can still contact the student.'**
  String get tRqRejectDemoIntro;

  /// No description provided for @tRqReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get tRqReject;

  /// No description provided for @tRqReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get tRqReason;

  /// No description provided for @tRqReasonHint.
  ///
  /// In en, this message translates to:
  /// **'The student sees this reason.'**
  String get tRqReasonHint;

  /// No description provided for @tStScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get tStScheduled;

  /// No description provided for @tStCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tStCompleted;

  /// No description provided for @tStPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tStPending;

  /// No description provided for @tSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or mobile'**
  String get tSearchHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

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
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

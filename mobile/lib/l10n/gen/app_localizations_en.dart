// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'LMS';

  @override
  String get appTagline => 'Learn from teachers you trust';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginIntro =>
      'Use your mobile number. We\'ll send you a one-time password.';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginTerms =>
      'By continuing, you agree to the Terms and Privacy Policy.';

  @override
  String get legalTermsLink => 'Terms of Use';

  @override
  String get legalPrivacyLink => 'Privacy Policy';

  @override
  String loginStep(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get loginStepMobile => 'Mobile number';

  @override
  String get loginStepVerify => 'Verify OTP';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get mobileHint => '10-digit mobile number';

  @override
  String get invalidMobile => 'Enter a valid 10-digit mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String otpSentTo(String mobile) {
    return 'OTP sent to $mobile.';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get verifyLogin => 'Verify and log in';

  @override
  String resendIn(int s) {
    return 'Resend OTP in ${s}s';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get adminWebOnly =>
      'Admin tools are on the website. Log in there to manage teachers.';

  @override
  String get logout => 'Log out';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get account => 'Account';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get changeMobile => 'Change mobile number';

  @override
  String get newMobile => 'New mobile number';

  @override
  String get mobileChanged => 'Mobile number changed';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountIntro =>
      'This removes your name, mobile number, email and photo. Your teacher keeps exam and attendance records as \"Deleted user\". This can\'t be undone.';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get tRequests => 'Requests';

  @override
  String get tStudents => 'Students';

  @override
  String get tClasses => 'Classes';

  @override
  String get tDoubts => 'Doubts';

  @override
  String get tDemoWaiting => 'Demo requests waiting';

  @override
  String get tEnrollWaiting => 'Students waiting to enroll';

  @override
  String get tOpenDoubts => 'Open doubts';

  @override
  String get tActiveStudents => 'Active students';

  @override
  String get tToday => 'Today\'s live classes';

  @override
  String get tNoClasses => 'No live classes';

  @override
  String get tClassesOnWeb =>
      'Schedule classes on the website; they appear here.';

  @override
  String get tDemoTab => 'Live demos';

  @override
  String get tEnrollTab => 'Enrollments';

  @override
  String get tNoDemos => 'No demo requests';

  @override
  String get tNoEnrollments => 'No students waiting';

  @override
  String get tNoStudents => 'No students yet';

  @override
  String get tNoDoubts => 'No open doubts';

  @override
  String get join => 'Join';

  @override
  String get schedule => 'Schedule';

  @override
  String get reschedule => 'Change time';

  @override
  String get sendWhatsApp => 'Send link on WhatsApp';

  @override
  String get waSent => 'Link sent ✓';

  @override
  String get waNotSent => 'WhatsApp message not sent';

  @override
  String get approve => 'Approve';

  @override
  String get approveStudent => 'Approve student';

  @override
  String approveTitle(String name) {
    return 'Approve $name';
  }

  @override
  String get approvedMsg => 'Student approved';

  @override
  String get batch => 'Batch';

  @override
  String get startDate => 'Start';

  @override
  String get endDate => 'End';

  @override
  String get needBatch => 'Choose a batch';

  @override
  String get needDates => 'Choose the start and end dates';

  @override
  String get dateOrder => 'End date must be on or after start date';

  @override
  String get needWhen => 'Choose the date and time';

  @override
  String get minReason => 'Write at least 5 characters';

  @override
  String get requiredField => 'This field is required';

  @override
  String accessUntil(String date) {
    return 'Access until $date';
  }

  @override
  String get attendance => 'Attendance';

  @override
  String get markAllPresent => 'Mark all present';

  @override
  String presentCount(int present, int total) {
    return '$present of $total present';
  }

  @override
  String get present => 'Present';

  @override
  String get absent => 'Absent';

  @override
  String get saveAttendance => 'Save attendance';

  @override
  String get saved => 'Saved';

  @override
  String get reply => 'Reply';

  @override
  String replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get yourReply => 'Your reply';

  @override
  String get sendReply => 'Send reply';

  @override
  String get replySent => 'Reply sent';

  @override
  String get cancel => 'Cancel';

  @override
  String get tryAgain => 'Try again';

  @override
  String get sHome => 'Home';

  @override
  String get sExams => 'Exams';

  @override
  String get sClasses => 'Classes';

  @override
  String get sDoubts => 'Doubts';

  @override
  String get sMore => 'More';

  @override
  String get sNextUp => 'Next up';

  @override
  String get sContinue => 'Continue';

  @override
  String get sMyCourses => 'My courses';

  @override
  String get sNoCourses => 'You\'re not enrolled in any course yet.';

  @override
  String get sBrowse => 'Browse courses';

  @override
  String sUntil(String date) {
    return 'Access until $date';
  }

  @override
  String get sReadOnly =>
      'Your teacher\'s account is inactive. You can still open lessons you completed.';

  @override
  String get sUpcoming => 'Upcoming live classes';

  @override
  String get sNoUpcoming => 'No upcoming live classes';

  @override
  String get sRequests => 'Requests you sent';

  @override
  String get sLessons => 'Lessons';

  @override
  String get sMarkComplete => 'Mark as complete';

  @override
  String get sCompleted => 'Completed';

  @override
  String get sOpenNotes => 'Open notes';

  @override
  String get sOpenLink => 'Open link';

  @override
  String get sWatchOnSite => 'Watch video';

  @override
  String get sNoLessons => 'No lessons yet';

  @override
  String get sLocked => 'Locked';

  @override
  String get sDownload => 'Download';

  @override
  String get sDownloaded => 'Downloaded';

  @override
  String sDownloading(String pct) {
    return 'Downloading $pct%';
  }

  @override
  String get sPaused => 'Paused';

  @override
  String get sQueued => 'Waiting…';

  @override
  String get sWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String sNotEnoughSpace(String mb) {
    return 'Not enough space. Free up $mb MB';
  }

  @override
  String get sDeviceLimit =>
      'Downloads are allowed on 2 devices. Remove one in Profile → Downloads.';

  @override
  String get sDownloadFailed => 'Download failed. Try again.';

  @override
  String get sLicenseExpired =>
      'Connect to the internet to keep watching offline';

  @override
  String sRemoved(String title, String reason) {
    return 'Removed: $title ($reason)';
  }

  @override
  String get sReasonSubscription => 'subscription ended';

  @override
  String get sReasonTeacher => 'teacher inactive';

  @override
  String get sReasonPaused => 'access paused';

  @override
  String get sReasonDevice => 'device removed';

  @override
  String get sReasonOther => 'no longer available';

  @override
  String get sDownloads => 'Downloads';

  @override
  String get sNoDownloads => 'No downloaded videos';

  @override
  String sStorageUsed(String size) {
    return 'Using $size on this phone';
  }

  @override
  String get sWifiOnly => 'Download on Wi-Fi only';

  @override
  String get sDeleteAll => 'Delete all';

  @override
  String get sDelete => 'Delete';

  @override
  String get sPause => 'Pause';

  @override
  String get sResume => 'Resume';

  @override
  String sExpires(String date) {
    return 'Watch offline until $date';
  }

  @override
  String get sDevices => 'Devices with downloads';

  @override
  String get sRemove => 'Remove';

  @override
  String get sThisDevice => 'This phone';

  @override
  String get sChooseCourse => 'Choose a course';

  @override
  String get sStart => 'Start';

  @override
  String get sResumeExam => 'Resume';

  @override
  String get sFinalLocked => 'Finish all Unit Tests to unlock the Final Exam.';

  @override
  String get sNoAttempts => 'No attempts left';

  @override
  String sAttemptsLeft(String n) {
    return 'Attempts left: $n';
  }

  @override
  String sBest(String pct) {
    return 'Best: $pct%';
  }

  @override
  String get sViewResult => 'View result';

  @override
  String get sNoExams => 'No exams yet';

  @override
  String get sSearchExams => 'Search exams';

  @override
  String get sExamsTodo => 'To do';

  @override
  String get sExamsDone => 'Done';

  @override
  String get sExamsLocked => 'Locked';

  @override
  String sQuestionN(String n) {
    return 'Question $n';
  }

  @override
  String get sYourAnswer => 'Your answer';

  @override
  String sAnswered(String n, int total) {
    return '$n of $total answered';
  }

  @override
  String get sSaving => 'Saving…';

  @override
  String get sSaved => 'Saved';

  @override
  String get sOffline => 'Offline — answers will sync';

  @override
  String get sSubmit => 'Submit exam';

  @override
  String get sSubmitTitle => 'Submit the exam?';

  @override
  String sSubmitBody(String n, int total) {
    return 'You answered $n of $total questions. You can\'t change answers after submitting.';
  }

  @override
  String get sKeepGoing => 'Keep answering';

  @override
  String get sSubmitNow => 'Submit now';

  @override
  String get sLeaveTitle => 'Leave the exam?';

  @override
  String get sLeaveBody =>
      'The timer keeps running even if you leave. Submit now to finish, or stay and keep answering.';

  @override
  String get sStay => 'Stay in the exam';

  @override
  String get sSubmitAndLeave => 'Submit and leave';

  @override
  String get sCorrect => 'Correct';

  @override
  String get sWrong => 'Not correct';

  @override
  String sTimeLeft(String time) {
    return 'Time left $time';
  }

  @override
  String get sResult => 'Result';

  @override
  String sRank(String rank, String of) {
    return 'Rank $rank of $of';
  }

  @override
  String get sPassed => 'Passed';

  @override
  String get sFailed => 'Not passed';

  @override
  String get sAuto => 'Submitted automatically when time ran out';

  @override
  String get sReview => 'Answer review';

  @override
  String get sSolutionImage => 'Solution image';

  @override
  String get sCorrectAnswer => 'Correct answer';

  @override
  String get sNotAnswered => 'Not answered';

  @override
  String get sAskDoubt => 'Ask a doubt';

  @override
  String get sQuestion => 'Your question';

  @override
  String get sSendToTeacher => 'Send to teacher';

  @override
  String get sDoubtSent => 'Doubt sent to your teacher';

  @override
  String get sNoDoubts => 'You haven\'t asked any doubts yet';

  @override
  String get sWaitingReply => 'Waiting for the teacher\'s reply';

  @override
  String get sProgress => 'Progress';

  @override
  String sLessonsDone(String done, int total) {
    return '$done of $total lessons completed';
  }

  @override
  String sAttendance(String pct, String attended, String held) {
    return 'Attendance: $pct% ($attended of $held classes)';
  }

  @override
  String get sProfile => 'Profile';

  @override
  String get sName => 'Name';

  @override
  String get sEducation => 'Education';

  @override
  String get sClass => 'Class / standard';

  @override
  String get sCity => 'City';

  @override
  String get sEmail => 'Email';

  @override
  String get sLanguage => 'Language';

  @override
  String get sNotifications => 'Notifications';

  @override
  String get sNoNotifications => 'No notifications';

  @override
  String get sMarkAllRead => 'Mark all as read';

  @override
  String get sLiveClasses => 'Live classes';

  @override
  String sOptional(String label) {
    return '$label (optional)';
  }

  @override
  String get pCourses => 'Courses';

  @override
  String get pSearch => 'Search courses';

  @override
  String get pNoResults => 'No courses match your search';

  @override
  String get pNoResultsHint =>
      'Try a different word, or clear the search to see every course.';

  @override
  String get pClearSearch => 'Clear search';

  @override
  String get pAll => 'All subjects';

  @override
  String get pAllLanguages => 'All languages';

  @override
  String get pFreeDemo => 'Free live demo';

  @override
  String get pAbout => 'About this course';

  @override
  String get pSeeAll => 'See all';

  @override
  String get sLatestExam => 'Latest exam';

  @override
  String get sExamNotStarted => 'Not started';

  @override
  String get sExamInProgress => 'In progress';

  @override
  String get sExamCompleted => 'Completed';

  @override
  String get sExamClosed => 'Closed';

  @override
  String get sExamNotOpen => 'Not open yet';

  @override
  String get sAllExams => 'All exams';

  @override
  String sAllClasses(int n) {
    return 'All classes ($n)';
  }

  @override
  String get sLiveNow => 'Live now';

  @override
  String get sDiscover => 'Explore courses';

  @override
  String get onbTitle1 => 'Learn from teachers you trust';

  @override
  String get onbBody1 =>
      'Live classes, recorded lessons and notes from your own teacher, in the language you like.';

  @override
  String get onbTitle2 => 'Practise and test yourself';

  @override
  String get onbBody2 =>
      'Unit tests and final exams with instant results, your rank and a review of every answer.';

  @override
  String get onbTitle3 => 'Keep learning, even offline';

  @override
  String get onbBody3 =>
      'Download lessons on Wi-Fi and watch without internet. Your progress syncs when you are back online.';

  @override
  String get onbNext => 'Next';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbStart => 'Get started';

  @override
  String get sYourAccount => 'Your account';

  @override
  String get tNeedsAttention => 'Needs your attention';

  @override
  String get pDemoBadge => 'Free demo';

  @override
  String pResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String get pLangEn => 'English';

  @override
  String get pLangMr => 'Marathi';

  @override
  String get pLangHi => 'Hindi';

  @override
  String pBy(String teacher) {
    return 'by $teacher';
  }

  @override
  String get pDemoVideos => 'Demo videos';

  @override
  String get pWatchDemo => 'Watch free demo';

  @override
  String get pIncludes => 'This course includes';

  @override
  String get pReadMore => 'Read more';

  @override
  String get pReadLess => 'Show less';

  @override
  String get pStatDuration => 'Duration';

  @override
  String get pStatSubjects => 'Subjects';

  @override
  String get pStatModules => 'Modules';

  @override
  String get pStatBatches => 'Batches';

  @override
  String pIncSubjects(int s, int m) {
    return '$s subjects · $m modules';
  }

  @override
  String pIncBatches(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n batches to choose from',
      one: '1 batch to choose from',
    );
    return '$_temp0';
  }

  @override
  String get pIncDemo => 'Free demo videos to try first';

  @override
  String get pIncDoubts => 'Ask your teacher doubts any time';

  @override
  String get pCurriculum => 'What you\'ll learn';

  @override
  String get pBatches => 'Batches';

  @override
  String get pRequestDemo => 'Request a live demo';

  @override
  String get pEnroll => 'Enroll now';

  @override
  String get pEnrolledBadge => 'Enrolled';

  @override
  String get pRequestedBadge => 'Requested';

  @override
  String get pEnrolledNote => 'You\'re enrolled in this course.';

  @override
  String get pGoToCourse => 'Go to course';

  @override
  String get pPendingTitle => 'Request sent';

  @override
  String pPendingNote(String teacher) {
    return 'Waiting for $teacher to approve. You\'ll be notified.';
  }

  @override
  String pRejectedNote(String reason) {
    return 'Your last request was declined: $reason';
  }

  @override
  String get pRejectedNoReason => 'Your last request was declined.';

  @override
  String get pEnrollAgain => 'Send a new request';

  @override
  String get pBlockedNote =>
      'The teacher has not allowed enrollment for you in this course.';

  @override
  String get pDemoSent =>
      'Request sent. The teacher will message you with the demo time.';

  @override
  String get pPreferredTime => 'Preferred time';

  @override
  String get pMessage => 'Message';

  @override
  String get pAcceptTerms => 'I accept the Terms and Privacy Policy';

  @override
  String get pWhatsAppOk => 'Send me class links on WhatsApp';

  @override
  String get pNeedTerms => 'Accept the Terms and Privacy Policy to continue';

  @override
  String get pContinue => 'Continue';

  @override
  String get pCreateAccount => 'Create your student account';

  @override
  String get pHaveAccount => 'Already have an account? Log in';

  @override
  String get pNewHere => 'New here? Create an account';

  @override
  String get pEnrollSend => 'Send enrollment request';

  @override
  String pEnrollSent(String teacher) {
    return 'Request sent. You\'ll be notified when $teacher approves it.';
  }

  @override
  String get pLoginToEnroll => 'Log in or create an account to enroll.';

  @override
  String get pOpenVideo => 'Play video';

  @override
  String get pCreate => 'Create account';

  @override
  String get sWatchOffline => 'Watch offline';

  @override
  String get sNeedCourse => 'Choose a course';

  @override
  String get sDemoTitle => 'Live demo request';

  @override
  String get sVideoDone => 'Video finished';

  @override
  String get sSave => 'Save';

  @override
  String get sLiveUpcoming => 'Upcoming';

  @override
  String get sLiveEnded => 'Ended';

  @override
  String get sLiveRecorded => 'Recorded';

  @override
  String get sLiveCancelled => 'Cancelled';

  @override
  String get sLiveJoin => 'Join class';

  @override
  String get sLiveRecordingSoon => 'Recording coming soon';

  @override
  String sLiveStartsAt(String when) {
    return 'Starts $when';
  }

  @override
  String get sLiveCancelledText => 'This class was cancelled.';

  @override
  String get sLiveJoinOpens =>
      'The Join button appears 10 minutes before the class.';

  @override
  String get sLiveJoinSoon => 'Join opens 10 min before';

  @override
  String get tAddMeetLink => 'Add Meet link';

  @override
  String get tGenerateLink => 'Generate link';

  @override
  String get tMeetLinkLabel => 'Google Meet link';

  @override
  String get tMeetLinkHint =>
      'Open meet.google.com, create a meeting and paste its link here.';

  @override
  String get tSaveLink => 'Save link';

  @override
  String get sLiveWaitingForLink => 'The teacher will share the link soon';

  @override
  String get sLiveUnscheduled => 'Not scheduled yet';

  @override
  String get sLiveScheduleSoon => 'Schedule coming soon';

  @override
  String get tLiveSchedule => 'Live schedule';

  @override
  String get tLiveScheduleIntro =>
      'Set the date of each live lesson for this batch. Leave a lesson empty to set it later.';

  @override
  String get tLiveScheduleEmpty => 'This course has no live lessons yet';

  @override
  String get tLiveScheduleSave => 'Save schedule';

  @override
  String get tLiveScheduleNothing => 'Fill a date for at least one lesson';

  @override
  String get tSetDate => 'Set date';

  @override
  String get tChooseCourse => 'Course';

  @override
  String get tChooseBatch => 'Batch';

  @override
  String get tOpenSchedule => 'Open schedule';

  @override
  String get tAddLiveClass => 'Add live class';

  @override
  String get tEditLiveClass => 'Edit live class';

  @override
  String get tAllBatches => 'All batches';

  @override
  String get tAllCourses => 'All courses';

  @override
  String get tAllDates => 'Filter by date';

  @override
  String get tTopic => 'Topic';

  @override
  String get tWhen => 'Date and time';

  @override
  String get tDuration => 'Duration (minutes)';

  @override
  String get tSaveClass => 'Save class';

  @override
  String get tCancelClass => 'Cancel class';

  @override
  String get tCancelClassAsk =>
      'Cancel this class? Students will see it as cancelled.';

  @override
  String get tKeepClass => 'Keep it';

  @override
  String get tEditClass => 'Edit';

  @override
  String get tPickDateTime => 'Pick date and time';

  @override
  String get tClassSaved => 'Class saved';

  @override
  String get tClassCancelled => 'Class cancelled';

  @override
  String get tDurationInvalid => 'Enter 5 to 600 minutes';

  @override
  String get pushOpen => 'Open';

  @override
  String get liveMic => 'Mic';

  @override
  String get liveCamera => 'Camera';

  @override
  String get liveShareScreen => 'Share screen';

  @override
  String get liveStopShare => 'Stop sharing';

  @override
  String get liveChat => 'Chat';

  @override
  String get liveLeave => 'Leave';

  @override
  String get liveEndClass => 'End class';

  @override
  String get liveBack => 'Back';

  @override
  String get liveConnecting => 'Joining the class…';

  @override
  String get liveRoomFailed => 'Could not join the class. Please try again.';

  @override
  String get liveChatHint => 'Type a message';

  @override
  String get liveSharingNoticeTitle => 'Sharing your screen';

  @override
  String get liveSharingNoticeText =>
      'Everyone in the class can see your screen.';

  @override
  String get tStartClass => 'Start class';

  @override
  String get liveBadge => 'LIVE';

  @override
  String get liveYou => 'You';

  @override
  String get liveFlip => 'Flip';

  @override
  String liveParticipants(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String get fFilters => 'Filters';

  @override
  String get fReset => 'Reset';

  @override
  String fShowResults(String n) {
    return 'Show results ($n)';
  }

  @override
  String get fTeacher => 'Teacher';

  @override
  String get pMore => 'More';

  @override
  String get mSecLearning => 'Learning';

  @override
  String get mSecSettings => 'Help & settings';

  @override
  String get mViewProfile => 'View profile';

  @override
  String get mLogoutTitle => 'Log out?';

  @override
  String get mLogoutBody =>
      'You will need your mobile number and an OTP to log in again.';

  @override
  String get pfEdit => 'Edit';

  @override
  String get sAgoNow => 'Just now';

  @override
  String sAgoMin(int n) {
    return '${n}m ago';
  }

  @override
  String sAgoHour(int n) {
    return '${n}h ago';
  }

  @override
  String sAgoDay(int n) {
    return '${n}d ago';
  }

  @override
  String get sTabUpcoming => 'Upcoming';

  @override
  String get sTabPast => 'Past';

  @override
  String get sNoPast => 'No past classes in the last 90 days';

  @override
  String get sPresent => 'Present';

  @override
  String get sAbsent => 'Absent';

  @override
  String get sWatchRecording => 'Watch recording';

  @override
  String get tEnrolled => 'Enrolled';

  @override
  String get tCalendar => 'Calendar';

  @override
  String get tManage => 'Manage access';

  @override
  String get tAccessOn => 'Access is on';

  @override
  String get tAccessHint =>
      'Turn access off to pause the student without removing them.';

  @override
  String get tNoClassesMonth => 'No classes with attendance this month.';

  @override
  String get tSave => 'Save';

  @override
  String get tPrograms => 'Programs';

  @override
  String get tAddProgram => 'Add program';

  @override
  String get tEditProgram => 'Edit program';

  @override
  String get tProgramTitle => 'Title';

  @override
  String get tNoPrograms => 'No programs yet';

  @override
  String get tEdit => 'Edit';

  @override
  String get tDelete => 'Delete';

  @override
  String get tDeleteAsk => 'Delete this? This can\'t be undone.';

  @override
  String get tCourse => 'Course';

  @override
  String get tOptional => 'optional';

  @override
  String get tMoreMenu => 'Teaching tools';

  @override
  String get tProfile => 'Public profile';

  @override
  String get tProfileSub => 'What students see on your public page.';

  @override
  String get tAboutYou => 'About you';

  @override
  String get tName => 'Name';

  @override
  String get tEmail => 'Email';

  @override
  String get tSubjects => 'Subjects you teach';

  @override
  String get tSubjectsHint => 'For example: Maths, Science';

  @override
  String get tExperience => 'Experience in years';

  @override
  String get tQualification => 'Qualification';

  @override
  String get tTeachLangs => 'Teaching languages';

  @override
  String get tTeachLangsHint => 'For example: Marathi, English';

  @override
  String get tBio => 'About me';

  @override
  String get tYourPhoto => 'Your photo';

  @override
  String get tChoosePhoto => 'Choose photo';

  @override
  String get tPublicPage => 'Public page';

  @override
  String get tSlug => 'Profile address';

  @override
  String get tSlugHint =>
      'Lowercase letters, numbers and dashes, for example suresh-patil';

  @override
  String get tIntroVideo => 'Intro video link';

  @override
  String get tWebsite => 'Website';

  @override
  String get tYoutube => 'YouTube';

  @override
  String get tFacebook => 'Facebook';

  @override
  String get tInstagram => 'Instagram';

  @override
  String get tLinkedin => 'LinkedIn';

  @override
  String get tCourseFees => 'Course fees';

  @override
  String get tFeeHint =>
      'Shown on the course page. No payment happens on this site.';

  @override
  String get tFeePlaceholder => 'For example: ₹3000 / year';

  @override
  String get tSaveFees => 'Save fees';

  @override
  String get tNoCoursesFee => 'Create a course first to set its fee.';

  @override
  String get tSaveChanges => 'Save changes';

  @override
  String get tUploadFailed => 'Upload failed. Try again.';

  @override
  String get tViewPublic => 'View public page';

  @override
  String get tCNew => 'New course';

  @override
  String get tCSearch => 'Search courses';

  @override
  String get tCFilterAll => 'All';

  @override
  String get tCNoMatch => 'No courses match your search.';

  @override
  String get tCStatTotal => 'Total courses';

  @override
  String get tCStatPublished => 'Published';

  @override
  String get tCStatDrafts => 'Drafts';

  @override
  String get tCStatLessons => 'Total lessons';

  @override
  String get tCCreateDraft => 'Create draft';

  @override
  String get tCTitle => 'Course title';

  @override
  String get tCSubject => 'Subject';

  @override
  String get tCLanguage => 'Teaching language';

  @override
  String get tCDescription => 'Full description';

  @override
  String get tCLessons => 'Lessons';

  @override
  String get tCEmpty =>
      'No courses yet. Create your first course to get started.';

  @override
  String get tCLangEn => 'English';

  @override
  String get tCLangMr => 'Marathi';

  @override
  String get tCLangHi => 'Hindi';

  @override
  String get tCLangOther => 'Other';

  @override
  String get tCBasics => 'Course details';

  @override
  String get tCDuration => 'Duration';

  @override
  String get tCDurationHint => 'For example: 10 months';

  @override
  String get tCFee => 'Fee (shown only)';

  @override
  String get tCFeeHint =>
      'Shown on the course page. No payment happens on this site.';

  @override
  String get tCThumbnail => 'Thumbnail';

  @override
  String get tCThumbnailUpload => 'Upload thumbnail';

  @override
  String get tCThumbnailHint =>
      '16:9 image, at least 1280×720, up to 5 MB. Without one, a cover with the course name is made for you.';

  @override
  String get tCDemoVideos => 'Demo videos';

  @override
  String get tCDemoHint =>
      'Demo video 1 is required, demo video 2 is optional. Anyone can watch them without logging in.';

  @override
  String get tCDemo1 => 'Demo video 1';

  @override
  String get tCDemo2 => 'Demo video 2';

  @override
  String get tCPublish => 'Publish course';

  @override
  String get tCUnpublish => 'Move back to draft';

  @override
  String get tCPublished => 'Course published';

  @override
  String get tCUnpublished => 'Course moved back to draft';

  @override
  String get tCLiveNote => 'This course is live on the public site.';

  @override
  String get tCNotReady => 'Finish these before publishing:';

  @override
  String get tCMissingTitle => 'Add a course title';

  @override
  String get tCMissingDescription => 'Write a description';

  @override
  String get tCMissingDemo => 'Add demo video 1';

  @override
  String get tCMissingContent => 'Add at least one lesson in the curriculum';

  @override
  String get tCTabDetails => 'Details';

  @override
  String get tCTabCurriculum => 'Curriculum';

  @override
  String get tCTabBatches => 'Batches';

  @override
  String get tCDuplicate => 'Duplicate course';

  @override
  String get tCDuplicateBody =>
      'A new draft is made with the same modules and lessons. Live lessons are copied without dates or recordings. Batches, students and exams are not copied.';

  @override
  String get tCDuplicated => 'Course copied';

  @override
  String get tBIntro =>
      'Batches group students by timing. Every batch sees the same lessons; live classes and exams can target one batch.';

  @override
  String get tBAdd => 'Add batch';

  @override
  String tBEdit(String name) {
    return 'Edit $name';
  }

  @override
  String get tBSave => 'Save batch';

  @override
  String get tBName => 'Batch name';

  @override
  String get tBNameHint => 'For example: Morning batch';

  @override
  String get tBTiming => 'Timing';

  @override
  String get tBTimingHint => 'For example: Mon–Fri 7–8 am';

  @override
  String get tBMax => 'Maximum students';

  @override
  String get tBEmpty => 'No batches yet';

  @override
  String get tBLiveSchedule => 'Live schedule';

  @override
  String get tStDraft => 'Draft';

  @override
  String get tStPublished => 'Published';

  @override
  String get tStActive => 'Active';

  @override
  String get tStClosed => 'Closed';

  @override
  String get tVSource => 'Video source';

  @override
  String get tVChoose => 'Choose how to add the video';

  @override
  String get tVUpload => 'Upload an MP4 file';

  @override
  String get tVLink => 'Video link';

  @override
  String get tVChooseFile => 'Choose an MP4 file';

  @override
  String get tVUploadHint =>
      'Up to 500 MB. If the connection drops, the upload continues from where it stopped.';

  @override
  String tVInvalid(String name) {
    return 'Enter a valid $name link';
  }

  @override
  String get tVOnlyMp4 => 'Only MP4 videos can be uploaded';

  @override
  String get tVTooBig =>
      'Videos can be up to 500 MB. Use a YouTube, Vimeo or Bunny link for longer videos.';

  @override
  String get tVUploaded => 'Video uploaded';

  @override
  String get tCourses => 'Courses';

  @override
  String get tStatus => 'Status';

  @override
  String get tKAddSubject => 'Add subject';

  @override
  String get tKEditSubject => 'Edit subject';

  @override
  String get tKAddModule => 'Add module';

  @override
  String get tKEditModule => 'Edit module';

  @override
  String get tKAddLesson => 'Add lesson';

  @override
  String get tKEditLesson => 'Edit lesson';

  @override
  String get tKDescription => 'Description';

  @override
  String get tKLessonTitle => 'Lesson title';

  @override
  String get tKType => 'Type';

  @override
  String get tKTypeVideo => 'Video';

  @override
  String get tKTypePdf => 'PDF notes';

  @override
  String get tKTypeLink => 'Link';

  @override
  String get tKTypeLive => 'Live class';

  @override
  String get tKPdfFile => 'PDF file';

  @override
  String get tKPdfHint => 'Up to 20 MB';

  @override
  String get tKPdfReady => 'PDF uploaded';

  @override
  String get tKLinkUrl => 'Web address';

  @override
  String get tKFreePreview => 'Free preview (anyone can open it)';

  @override
  String get tKFree => 'Free preview';

  @override
  String get tKNeedVideo => 'Add the video first';

  @override
  String get tKNeedPdf => 'Upload the PDF first';

  @override
  String get tKEmpty => 'No subjects yet';

  @override
  String get tKEmptyBody => 'Add a module, then add lessons to it.';

  @override
  String get tKModules => 'Modules';

  @override
  String get tKDefaultSubject => 'Course';

  @override
  String tKMoveUp(String name) {
    return 'Move $name up';
  }

  @override
  String tKMoveDown(String name) {
    return 'Move $name down';
  }

  @override
  String get tKName => 'Name';

  @override
  String get tKDateOptionalHint =>
      'Leave empty to set the date for each batch later';

  @override
  String get tKNeedDateForBatch => 'Choose a date and time for this batch';

  @override
  String get tKAddBatch => 'Add batch';

  @override
  String tKAddBatchTitle(String title) {
    return 'Schedule $title for a batch';
  }

  @override
  String tKDeleteLiveTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String tKDeleteLiveBody(String batches) {
    return 'This removes the lesson for every batch: $batches.';
  }

  @override
  String get tKAddRecording => 'Add recording';

  @override
  String get tKRemoveRecording => 'Remove recording';

  @override
  String get tKRecording => 'Recording';

  @override
  String get tKStageUpcoming => 'Upcoming';

  @override
  String get tKStageLive => 'Live now';

  @override
  String get tKStageEnded => 'Ended';

  @override
  String get tKStageRecorded => 'Recorded';

  @override
  String get tKStageCancelled => 'Cancelled';

  @override
  String get tKStageUnscheduled => 'Not scheduled yet';

  @override
  String get tKMeetHint =>
      'Optional. Paste a link, or press Generate link. You can also generate it later from Live classes.';

  @override
  String get tKGenerateNeedsDate => '(fill the date first)';

  @override
  String get tQBank => 'Question bank';

  @override
  String get tQAdd => 'Add question';

  @override
  String get tQEdit => 'Edit question';

  @override
  String get tQSave => 'Save question';

  @override
  String get tQSaved => 'Question saved';

  @override
  String get tQArchivedMsg =>
      'Question archived (it was already used in an exam)';

  @override
  String get tQDeletedMsg => 'Question deleted';

  @override
  String get tQChooseCourse => 'Choose a course';

  @override
  String get tQChooseModule => 'Choose a module';

  @override
  String get tQModule => 'Module';

  @override
  String get tQPickModule =>
      'Choose a course and module to see its question bank';

  @override
  String get tQEmpty => 'No questions in this module yet';

  @override
  String get tQType => 'Question type';

  @override
  String get tQDifficulty => 'Difficulty';

  @override
  String get tQQuestion => 'Question';

  @override
  String get tQTypeMcq => 'MCQ';

  @override
  String get tQTypeTf => 'True / False';

  @override
  String get tQTypeFill => 'Fill in the blank';

  @override
  String get tQTypeMulti => 'Multiple correct';

  @override
  String get tQEasy => 'Easy';

  @override
  String get tQMedium => 'Medium';

  @override
  String get tQHard => 'Hard';

  @override
  String get tQOptionsMcq => 'Options (tick the one correct answer)';

  @override
  String get tQOptionsMulti => 'Options (tick every correct answer)';

  @override
  String tQOption(String letter) {
    return 'Option $letter';
  }

  @override
  String get tQCorrect => 'Correct';

  @override
  String get tQAddOption => 'Add option';

  @override
  String get tQSectionBasics => 'Question details';

  @override
  String get tQSectionScoring => 'Marks and solution';

  @override
  String get tQCorrectAnswer => 'Correct answer';

  @override
  String get tQAccepted => 'Accepted answers';

  @override
  String get tQAcceptedHint =>
      'Separate answers with ; (for example: Mumbai; Bombay). Case and extra spaces are ignored.';

  @override
  String get tQMarks => 'Marks';

  @override
  String get tQNegative => 'Negative marks';

  @override
  String get tQNegativeHint =>
      'Taken off for a wrong answer when the exam uses negative marking';

  @override
  String get tQExplanation => 'Explanation';

  @override
  String get tQExplanationHint => 'Shown to students in the answer review';

  @override
  String tQMarksShort(String marks, String neg) {
    return '$marks marks, −$neg';
  }

  @override
  String tQAcceptedShort(String list) {
    return 'Accepted: $list';
  }

  @override
  String get tQVersionNote =>
      'If this question was already used in an exam, saving creates a new version and keeps the old one for past results.';

  @override
  String get tQErrText => 'Write the question';

  @override
  String get tQErrTf => 'Choose True or False as the correct answer';

  @override
  String get tQErrAccepted => 'Add at least one accepted answer';

  @override
  String get tQErrMcq => 'Tick exactly one correct option';

  @override
  String get tQErrMulti => 'Tick at least one correct option';

  @override
  String get tQErrOptions => 'Add at least two options';

  @override
  String get tQErrMarks => 'Marks must be more than 0';

  @override
  String get tQErrNegative => 'Negative marks cannot be more than marks';

  @override
  String get tQSolutionImage => 'Solution image';

  @override
  String get tQSolutionImageHint =>
      'Photo of the worked solution, e.g. a sum solved on paper. JPG, PNG or WebP, up to 5 MB. Shown to students in the answer review.';

  @override
  String get tQRemoveImage => 'Remove image';

  @override
  String get tIOpen => 'Import from Excel';

  @override
  String get tITitle => 'Import questions from Excel';

  @override
  String get tIIntro =>
      'Download the template, fill one question per row, then upload it here. Valid rows are imported; rows with problems are listed so you can fix them.';

  @override
  String get tITemplate => 'Download template';

  @override
  String get tIFile => 'Excel file (.xlsx)';

  @override
  String get tIRun => 'Import questions';

  @override
  String tISummary(String imported) {
    return '$imported questions imported.';
  }

  @override
  String tISummaryErrors(String imported, String count) {
    return '$imported questions imported. $count rows need fixing.';
  }

  @override
  String get tIDownload => 'Download error report';

  @override
  String get tIRow => 'Row';

  @override
  String get tIField => 'Column';

  @override
  String get tIProblem => 'Problem';

  @override
  String get tStArchived => 'Archived';

  @override
  String get tClose => 'Close';

  @override
  String get tExams => 'Exams';

  @override
  String get tExNew => 'New exam';

  @override
  String get tExPickCourse => 'Choose a course to see its exams';

  @override
  String get tExFinalResults => 'Final results';

  @override
  String get tExEmpty => 'No exams yet';

  @override
  String get tExAttempts => 'Attempts';

  @override
  String get tExResults => 'Results';

  @override
  String get tExNoFinal => 'No students have taken a graded exam yet';

  @override
  String get tExWeighted => 'Weighted total';

  @override
  String get tExResult => 'Result';

  @override
  String get tExNewTitle => 'New exam';

  @override
  String get tExUntitled => 'Untitled exam';

  @override
  String get tExSaveDraft => 'Save draft';

  @override
  String get tExPublish => 'Publish exam';

  @override
  String get tExSaved => 'Exam saved';

  @override
  String get tExPublished =>
      'Exam published. Students in the chosen batches were notified.';

  @override
  String get tExProblems => 'Fix these before publishing:';

  @override
  String get tExSaveFirst =>
      'You have unsaved changes. Save the draft to check it again.';

  @override
  String get tExLockedNote =>
      'This exam is published. Create a new exam to change it.';

  @override
  String get tExTitle => 'Exam title';

  @override
  String get tExScope => 'Scope';

  @override
  String get tExScopeLabel => 'Questions come from';

  @override
  String get tExScopeModule => 'One module';

  @override
  String get tExScopeModules => 'Several modules';

  @override
  String get tExScopeCourse => 'The whole course';

  @override
  String get tExMode => 'Mode';

  @override
  String get tExModeMock => 'Mock (timed, counted)';

  @override
  String get tExModePractice => 'Practice (no timer, not counted)';

  @override
  String get tExMockHint =>
      'Timer with auto-submit, passing %, attempt limit; results after submit.';

  @override
  String get tExPracticeHint =>
      'No timer, answers shown straight away, unlimited attempts, not counted in the final result.';

  @override
  String get tExQuestions => 'Questions';

  @override
  String get tExSelection => 'How questions are chosen';

  @override
  String get tExSelRandom => 'Random for each student';

  @override
  String get tExSelManual => 'I\'ll choose them';

  @override
  String tExAvailable(String easy, String medium, String hard) {
    return 'Available: $easy easy, $medium medium, $hard hard';
  }

  @override
  String get tExTotalMarks => 'Total marks';

  @override
  String get tExCategory => 'Category and weightage';

  @override
  String get tExCategoryLabel => 'Category';

  @override
  String get tExCatUnit1 => 'Unit Test 1';

  @override
  String get tExCatUnit2 => 'Unit Test 2';

  @override
  String get tExCatFinal => 'Final Exam';

  @override
  String get tExCatPractice => 'Practice';

  @override
  String get tExWeightage => 'Weightage %';

  @override
  String get tExWeightHint =>
      'Graded exams of a course must add up to 100% before the Final Exam is published.';

  @override
  String get tExPracticeWeight =>
      'Practice tests don\'t count toward the final result.';

  @override
  String get tExBatches => 'Batches';

  @override
  String get tExBatchesHint =>
      'Leave all unticked to give this exam to every batch.';

  @override
  String get tExOptions => 'Options';

  @override
  String get tExTimeLimit => 'Time limit (minutes)';

  @override
  String get tExPassing => 'Passing %';

  @override
  String get tExAttemptLimit => 'Attempt limit';

  @override
  String get tExAttemptsHint => 'Leave empty for unlimited';

  @override
  String get tExStartsAt => 'Opens at';

  @override
  String get tExEndsAt => 'Due date';

  @override
  String get tExStartsHint =>
      'Students cannot start the exam before this time.';

  @override
  String get tExEndsHint =>
      'A due date, not a lock. After it students can still take the exam and it is marked Late. To stop it completely, unpublish the exam.';

  @override
  String get tExNegative => 'Use negative marking';

  @override
  String get tExShuffleQ => 'Shuffle question order';

  @override
  String get tExShuffleO => 'Shuffle option order';

  @override
  String get tExAllowLateOff =>
      'After the Due date nobody can start this exam. Students who did not take it will not unlock the Final Exam, so use this carefully.';

  @override
  String get tExAfterDue => 'After the due date';

  @override
  String get tExLateYes => 'Students can still take the exam (shown as Late)';

  @override
  String get tExLateNo => 'Exam is closed (nobody can start it)';

  @override
  String tRsTitle(String exam) {
    return 'Results: $exam';
  }

  @override
  String get tRsSubtitle =>
      'Best attempt per student. Equal marks rank the earlier submission first.';

  @override
  String get tRsEmpty => 'No submitted attempts yet';

  @override
  String get tRsRank => 'Rank';

  @override
  String get tRsMarks => 'Marks';

  @override
  String get tRsLate => 'Late';

  @override
  String get tExMobile => 'Mobile number';

  @override
  String get tExDate => 'Date';

  @override
  String get tStApproved => 'Approved';

  @override
  String get tStRejected => 'Rejected';

  @override
  String tDHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get tDNewCourse => 'New course';

  @override
  String get tDScheduleClass => 'Schedule live class';

  @override
  String get tDShortcuts => 'Shortcuts';

  @override
  String get tDShortcutQuestions => 'Add questions';

  @override
  String get tDShortcutExam => 'Create a test';

  @override
  String get tDShortcutAttendance => 'Check attendance';

  @override
  String get tDShortcutProfile => 'Edit public profile';

  @override
  String get tDSetupTitle => 'Get started';

  @override
  String get tDSetupSubtitle => 'Two quick steps and students can find you.';

  @override
  String tDSetupProgress(String done, int total) {
    return '$done of $total done';
  }

  @override
  String get tDSetupDone => 'Done';

  @override
  String get tDSetupProfile => 'Set up your public profile';

  @override
  String get tDSetupProfileHint =>
      'Add a short bio and your subjects. This is what students see first.';

  @override
  String get tDSetupCourse => 'Publish your first course';

  @override
  String get tDSetupCourseHint =>
      'Add lessons to your course, then publish it so students can find and join it.';

  @override
  String get tStOpen => 'Open';

  @override
  String get tStAnswered => 'Answered';

  @override
  String get tDbEditReply => 'Edit reply';

  @override
  String get tDbAttachment => 'Attachment';

  @override
  String get tRqStartDemo => 'Start demo';

  @override
  String get tRqMarkDone => 'Mark done';

  @override
  String tRqRejectDemoTitle(String name) {
    return 'Reject demo request from $name';
  }

  @override
  String tRqRejectEnrollTitle(String name) {
    return 'Reject enrollment of $name';
  }

  @override
  String get tRqRejectDemoIntro =>
      'The request is closed. You can still contact the student.';

  @override
  String get tRqReject => 'Reject';

  @override
  String get tRqReason => 'Reason';

  @override
  String get tRqReasonHint => 'The student sees this reason.';

  @override
  String get tStScheduled => 'Scheduled';

  @override
  String get tStCompleted => 'Completed';

  @override
  String get tStPending => 'Pending';

  @override
  String get tSearchHint => 'Name or mobile';
}

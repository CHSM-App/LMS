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
  String get sendWhatsApp => 'Send on WhatsApp';

  @override
  String get waSent => 'Sent ✓';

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
}

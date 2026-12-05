import 'package:flutter/foundation.dart';
// Plain immutable models for the light teacher app (hand-written fromJson; see ledger ruling on codegen).

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v as String);

class TodayClass {
  const TodayClass({required this.id, required this.topic, required this.startsAt, required this.course, this.meetLink, this.batch});
  final int id;
  final String topic;
  final DateTime startsAt;

  /// Null until the teacher adds the Google Meet link.
  final String? meetLink;
  final String course;
  final String? batch;

  factory TodayClass.fromJson(Map<String, dynamic> j) => TodayClass(
        id: j['id'] as int,
        topic: j['topic'] as String,
        startsAt: DateTime.parse(j['startsAt'] as String),
        meetLink: j['meetLink'] as String?,
        course: j['course'] as String,
        batch: j['batch'] as String?,
      );
}

class TeacherDashboardData {
  const TeacherDashboardData({required this.pendingDemoRequests, required this.pendingEnrollments, required this.openDoubts, required this.activeStudents, required this.todaysClasses, this.profileDone, this.hasCourse});
  final bool? profileDone; // null = the API sent no setup info
  final bool? hasCourse;
  final int pendingDemoRequests;
  final int pendingEnrollments;
  final int openDoubts;
  final int activeStudents;
  final List<TodayClass> todaysClasses;

  factory TeacherDashboardData.fromJson(Map<String, dynamic> j) => TeacherDashboardData(
        pendingDemoRequests: j['pendingDemoRequests'] as int,
        pendingEnrollments: j['pendingEnrollments'] as int,
        openDoubts: j['openDoubts'] as int,
        activeStudents: j['activeStudents'] as int,
        todaysClasses: (j['todaysClasses'] as List).map((e) => TodayClass.fromJson(e as Map<String, dynamic>)).toList(),
        profileDone: (j['setup'] as Map<String, dynamic>?)?['profileDone'] as bool?,
        hasCourse: (j['setup'] as Map<String, dynamic>?)?['hasCourse'] as bool?,
      );
}

class DemoRequest {
  const DemoRequest({required this.id, required this.name, required this.mobile, required this.education, required this.courseTitle, required this.status, this.meetLink, this.scheduledAt, this.message, this.whatsappSentAt});
  final int id;
  final String name;
  final String mobile;
  final String education;
  final String courseTitle;
  final String status;
  final String? meetLink;
  final DateTime? scheduledAt;
  final String? message;
  final DateTime? whatsappSentAt;

  factory DemoRequest.fromJson(Map<String, dynamic> j) => DemoRequest(
        id: j['id'] as int,
        name: j['name'] as String,
        mobile: j['mobile'] as String,
        education: (j['education'] ?? '') as String,
        courseTitle: (j['course'] as Map<String, dynamic>)['title'] as String,
        status: j['status'] as String,
        meetLink: j['meetLink'] as String?,
        scheduledAt: _date(j['scheduledAt']),
        message: j['message'] as String?,
        whatsappSentAt: _date(j['whatsappSentAt']),
      );
}

class EnrollmentRequest {
  const EnrollmentRequest({required this.id, required this.studentName, required this.studentMobile, required this.courseId, required this.courseTitle, required this.status, this.batchName, this.message});
  final int id;
  final String studentName;
  final String studentMobile;
  final int courseId;
  final String courseTitle;
  final String status;
  final String? batchName;
  final String? message;

  factory EnrollmentRequest.fromJson(Map<String, dynamic> j) {
    final s = j['student'] as Map<String, dynamic>;
    final c = j['course'] as Map<String, dynamic>;
    final b = j['batch'] as Map<String, dynamic>?;
    return EnrollmentRequest(
      id: j['id'] as int,
      studentName: s['name'] as String,
      studentMobile: (s['mobile'] ?? '') as String,
      courseId: c['id'] as int,
      courseTitle: c['title'] as String,
      status: j['status'] as String,
      batchName: b?['name'] as String?,
      message: j['message'] as String?,
    );
  }
}

class Batch {
  const Batch({required this.id, required this.name, required this.status, required this.studentCount, this.maxStudents, this.startDate, this.endDate, this.timingText});
  final int id;
  final String name;
  final String status;
  final int studentCount;
  final int? maxStudents;
  final String? startDate;
  final String? endDate;
  final String? timingText;

  factory Batch.fromJson(Map<String, dynamic> j) => Batch(
        id: j['id'] as int,
        name: j['name'] as String,
        status: j['status'] as String,
        studentCount: (j['studentCount'] ?? 0) as int,
        maxStudents: j['maxStudents'] as int?,
        startDate: j['startDate'] as String?,
        endDate: j['endDate'] as String?,
        timingText: j['timingText'] as String?,
      );
}

class StudentRow {
  const StudentRow({required this.publicId, required this.name, required this.mobile, required this.courseId, required this.courseTitle, required this.subscriptionStatus, this.batchName, this.startDate, this.endDate, this.accessEnabled = true, this.enrollmentId = 0, this.batchId, this.enrolledAt, this.attHeld = 0, this.attAttended = 0, this.attPct = 0});
  final String publicId;
  final String name;
  final String mobile;
  final int courseId;
  final String courseTitle;
  final String subscriptionStatus;
  final String? batchName;
  final String? startDate;
  final String? endDate;
  final bool accessEnabled;
  final int enrollmentId;
  final int? batchId;
  final String? enrolledAt;
  final int attHeld;
  final int attAttended;
  final int attPct;

  factory StudentRow.fromJson(Map<String, dynamic> j) {
    final c = j['course'] as Map<String, dynamic>;
    final b = j['batch'] as Map<String, dynamic>?;
    final a = (j['attendance'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    return StudentRow(
      publicId: j['publicId'] as String,
      name: j['name'] as String,
      mobile: (j['mobile'] ?? '') as String,
      courseId: c['id'] as int,
      courseTitle: c['title'] as String,
      subscriptionStatus: j['subscriptionStatus'] as String,
      batchName: b?['name'] as String?,
      startDate: j['startDate'] as String?,
      endDate: j['endDate'] as String?,
      accessEnabled: (j['accessEnabled'] ?? true) as bool,
      enrollmentId: (j['enrollmentId'] ?? 0) as int,
      batchId: b?['id'] as int?,
      enrolledAt: j['enrolledAt'] as String?,
      attHeld: (a['held'] ?? 0) as int,
      attAttended: (a['attended'] ?? 0) as int,
      attPct: (a['pct'] ?? 0) as int,
    );
  }
}

class LiveClass {
  const LiveClass({required this.id, required this.topic, required this.courseTitle, required this.startsAt, required this.status, this.meetLink, this.needsMeetLink = false, this.batchName, this.courseId = 0, this.batchId, this.durationMin = 60});
  final int id;
  final String topic;
  final String courseTitle;
  final DateTime startsAt;

  /// Null until the teacher adds the Google Meet link.
  final String? meetLink;

  /// Scheduled or live with no Meet link yet: show "Add Meet link".
  final bool needsMeetLink;
  final String status;
  final String? batchName;
  final int courseId;
  final int? batchId;
  final int durationMin;

  factory LiveClass.fromJson(Map<String, dynamic> j) => LiveClass(
        id: j['id'] as int,
        topic: j['topic'] as String,
        courseTitle: (j['course'] as Map<String, dynamic>)['title'] as String,
        startsAt: DateTime.parse(j['startsAt'] as String),
        meetLink: j['meetLink'] as String?,
        needsMeetLink: j['needsMeetLink'] == true,
        status: j['status'] as String,
        batchName: (j['batch'] as Map<String, dynamic>?)?['name'] as String?,
        courseId: ((j['course'] as Map<String, dynamic>)['id'] as num?)?.toInt() ?? 0,
        batchId: ((j['batch'] as Map<String, dynamic>?)?['id'] as num?)?.toInt(),
        durationMin: (j['durationMin'] as num?)?.toInt() ?? 60,
      );
}

class AttendanceRow {
  const AttendanceRow({required this.studentPublicId, required this.name, required this.present});
  final String studentPublicId;
  final String name;
  final bool? present;

  AttendanceRow copyWith({bool? present}) => AttendanceRow(studentPublicId: studentPublicId, name: name, present: present ?? this.present);

  factory AttendanceRow.fromJson(Map<String, dynamic> j) =>
      AttendanceRow(studentPublicId: j['studentPublicId'] as String, name: j['name'] as String, present: j['present'] as bool?);
}

class Doubt {
  const Doubt({required this.id, required this.studentName, required this.courseTitle, required this.question, required this.status, this.reply, required this.createdAt, this.attachmentUrl});
  final String? attachmentUrl;
  final int id;
  final String studentName;
  final String courseTitle;
  final String question;
  final String status;
  final String? reply;
  final DateTime createdAt;

  factory Doubt.fromJson(Map<String, dynamic> j) => Doubt(
        id: j['id'] as int,
        studentName: (j['student'] as Map<String, dynamic>)['name'] as String,
        courseTitle: (j['course'] as Map<String, dynamic>)['title'] as String,
        question: j['question'] as String,
        status: j['status'] as String,
        reply: j['reply'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        attachmentUrl: j['attachmentUrl'] as String?,
      );
}

class WhatsAppResult {
  const WhatsAppResult({required this.sent, this.message, this.fallbackUrl});
  final bool sent;
  final String? message;
  final String? fallbackUrl;
}

/// A course of the teacher (for choosing which course's live schedule to open).
@immutable
/// A class programme (website "Programs"): a titled date/time, optionally tied to a course and batch.
class ClassProgram {
  const ClassProgram({required this.id, required this.title, required this.startsAt, this.courseId, this.courseTitle, this.batchId, this.batchName});
  final int id;
  final String title;
  final DateTime startsAt;
  final int? courseId;
  final String? courseTitle;
  final int? batchId;
  final String? batchName;

  factory ClassProgram.fromJson(Map<String, dynamic> j) {
    final c = j['course'] as Map<String, dynamic>?;
    final b = j['batch'] as Map<String, dynamic>?;
    return ClassProgram(
      id: j['id'] as int,
      title: j['title'] as String,
      startsAt: DateTime.parse(j['startsAt'] as String),
      courseId: c?['id'] as int?,
      courseTitle: c?['title'] as String?,
      batchId: b?['id'] as int?,
      batchName: b?['name'] as String?,
    );
  }
}

class TeacherCourseRef {
  const TeacherCourseRef({required this.id, required this.title});
  final int id;
  final String title;

  factory TeacherCourseRef.fromJson(Map<String, dynamic> j) => TeacherCourseRef(id: j['id'] as int, title: j['title'] as String);
}

/// One live lesson in a batch's live schedule. No start time: the batch has no session of it yet.
@immutable
class LiveScheduleRow {
  const LiveScheduleRow({required this.slotId, required this.title, required this.moduleName, this.startsAt, this.stage});
  final String slotId;
  final String title;
  final String moduleName;
  final DateTime? startsAt;
  final String? stage;

  bool get scheduled => startsAt != null;

  factory LiveScheduleRow.fromJson(Map<String, dynamic> j) {
    final session = j['session'] as Map<String, dynamic>?;
    return LiveScheduleRow(
      slotId: j['slotId'] as String,
      title: j['title'] as String,
      moduleName: ((j['module'] as Map<String, dynamic>?)?['name'] ?? '') as String,
      startsAt: session?['startsAt'] == null ? null : DateTime.parse(session!['startsAt'] as String),
      stage: session?['stage'] as String?,
    );
  }
}

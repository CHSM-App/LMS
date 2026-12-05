import 'dart:io';
import 'dart:math' as math;

import 'package:path_provider/path_provider.dart';

import '../../core/network/api_client.dart';
import '../models/teacher_models.dart';

/// Light teacher app (DECISIONS.md): requests, students, live classes, attendance, doubts.
abstract class TeacherRepository {
  Future<TeacherDashboardData> dashboard();
  Future<List<DemoRequest>> demoRequests({String? status});
  Future<void> scheduleDemo(int id, DateTime when, {String? meetLink});
  Future<WhatsAppResult> sendWhatsApp(int id);
  Future<void> setDemoStatus(int id, String status);
  Future<List<EnrollmentRequest>> enrollments({String? status});
  Future<List<Batch>> batches(int courseId);
  Future<void> approveEnrollment(int id, {required int batchId, required String startDate, required String endDate});
  Future<void> rejectEnrollment(int id, String reason);
  Future<List<StudentRow>> students({int? courseId});
  Future<void> setAccess(String studentPublicId, int courseId, {required String startDate, required String endDate, required bool accessEnabled});
  Future<void> moveBatch(int enrollmentId, int batchId);
  Future<Map<String, dynamic>> profile();
  Future<void> saveProfile(Map<String, dynamic> body);

  /// Small file upload (kind: photo, thumbnail, pdf ...). Returns the stored key and a signed url.
  Future<({String key, String url})> uploadSmall(String kind, String filePath);

  /// Courses as the API returns them (the course editor and fees send them back).
  Future<List<Map<String, dynamic>>> rawCourses();
  Future<void> updateCourse(int id, Map<String, dynamic> body);
  Future<Map<String, dynamic>> courseDetail(int id);
  /// Creates a draft course and returns its id.
  Future<int> createCourse(Map<String, dynamic> body);
  /// Publish or move back to draft. Throws ApiException code NOT_READY with details.missing when something is missing.
  Future<void> setCourseStatus(int id, String status);
  /// Copies a course as a new draft and returns the new id.
  Future<int> duplicateCourse(int id);
  /// Creates (id null) or updates a batch.
  Future<void> saveBatch(int courseId, {int? id, required Map<String, dynamic> body});

  /// Uploads a large file (video) in 5 MB chunks and returns its key. A failed chunk resumes from where the server stopped.
  /// Pass [uploadId] (from an [UploadFailed]) to continue an earlier upload. [cancelled] is checked between chunks.
  Future<String> uploadResumable(String kind, String filePath, {void Function(double percent)? onProgress, String? uploadId, bool Function()? cancelled});
  /// The course curriculum as the API returns it: { subjects: [{ id, name, description, modules: [{ id, name, contents: [...] }] }] }.
  Future<Map<String, dynamic>> curriculum(int courseId);

  /// Any teacher endpoint that needs no model of its own (curriculum edits, ordering, recordings). method: get, post, put or delete.
  Future<dynamic> call(String method, String path, [Object? body]);
  /// Bulk question import (.xlsx) into a module. Returns { imported, errors: [{row, field, message}], errorFileUrl }.
  Future<Map<String, dynamic>> importQuestions(int moduleId, String filePath);

  /// Saves the Excel import template to a temporary file and returns its path.
  Future<String> downloadImportTemplate();
  /// Starts a scheduled LiveKit demo as host: the room url and a host token (POST /teacher/demo-requests/{id}/start).
  Future<({String url, String token})> startDemo(int id);
  Future<List<ClassProgram>> programs();
  Future<void> saveProgram({int? id, required String title, required DateTime startsAt, int? courseId, int? batchId});
  Future<void> deleteProgram(int id);

  /// One student's attendance for a month ("YYYY-MM"): { courses: [{id,title}], days: [{date, classes: [{liveClassId, course, topic, time, present}]}] }.
  Future<Map<String, dynamic>> studentAttendance(String studentPublicId, String month);
  Future<List<LiveClass>> liveClasses();
  /// Creates a live class (id null) or updates one. batchId null = all batches of the course.
  Future<void> saveLiveClass({int? id, required int courseId, int? batchId, required String topic, required DateTime startsAt, required int durationMin, String? meetLink, String status = 'scheduled'});
  Future<void> cancelLiveClass(int id);

  /// Starts a LiveKit class as host: the room url and a host token (POST /teacher/live-classes/{id}/start).
  Future<({String url, String token})> startLiveClass(int id);

  /// Ends a LiveKit class for everyone (idempotent).
  Future<void> endLiveClass(int id);
  Future<List<TeacherCourseRef>> courses();
  Future<List<LiveScheduleRow>> liveSchedule(int courseId, int batchId);
  /// dates: slotId -> start time. All lessons are scheduled for the batch in one call (all or nothing).
  /// links: slotId -> Meet link made with [generateMeetLink] (optional).
  Future<void> saveLiveSchedule(int courseId, int batchId, Map<String, DateTime> dates, {Map<String, String> links = const {}});
  Future<void> setMeetLink(int liveClassId, String meetLink);
  /// "Generate link" in a schedule form: returns a new Meet link, saves nothing. Throws ApiException when links are not set up.
  Future<String> generateMeetLink({required String topic, required DateTime startsAt, required int durationMin});
  /// "Generate link" on a saved class that has no link yet.
  Future<void> generateClassLink(int liveClassId);
  Future<List<AttendanceRow>> attendance(int liveClassId);
  Future<void> saveAttendance(int liveClassId, List<AttendanceRow> rows);
  Future<List<Doubt>> doubts({String? status});
  Future<void> replyDoubt(int id, String reply);
}

/// A resumable upload that gave up; [uploadId] lets the caller continue it.
class UploadFailed implements Exception {
  const UploadFailed(this.message, this.uploadId);
  final String message;
  final String? uploadId;
  @override
  String toString() => message;
}

class UploadCancelled implements Exception {
  const UploadCancelled();
}

class ApiTeacherRepository implements TeacherRepository {
  ApiTeacherRepository(this.api);
  final ApiClient api;

  List<Map<String, dynamic>> _list(dynamic data) => (data as List).cast<Map<String, dynamic>>();

  @override
  Future<TeacherDashboardData> dashboard() async => TeacherDashboardData.fromJson(await api.get('/teacher/dashboard') as Map<String, dynamic>);

  @override
  Future<List<DemoRequest>> demoRequests({String? status}) async =>
      _list(await api.get('/teacher/demo-requests', query: {'status': ?status})).map(DemoRequest.fromJson).toList();

  @override
  Future<void> scheduleDemo(int id, DateTime when, {String? meetLink}) =>
      api.post('/teacher/demo-requests/$id/schedule', {'scheduledAt': when.toUtc().toIso8601String(), if (meetLink != null && meetLink.isNotEmpty) 'meetLink': meetLink});

  @override
  Future<WhatsAppResult> sendWhatsApp(int id) async {
    try {
      await api.post('/teacher/demo-requests/$id/send-whatsapp');
      return const WhatsAppResult(sent: true);
    } on ApiException catch (e) {
      return WhatsAppResult(sent: false, message: e.message, fallbackUrl: e.details?['fallbackUrl'] as String?);
    }
  }

  @override
  Future<void> setDemoStatus(int id, String status) => api.post('/teacher/demo-requests/$id/${status == 'rejected' ? 'reject' : 'complete'}');

  @override
  Future<List<EnrollmentRequest>> enrollments({String? status}) async =>
      _list(await api.get('/teacher/enrollments', query: {'status': ?status})).map(EnrollmentRequest.fromJson).toList();

  @override
  Future<List<Batch>> batches(int courseId) async => _list(await api.get('/teacher/courses/$courseId/batches')).map(Batch.fromJson).toList();

  @override
  Future<void> approveEnrollment(int id, {required int batchId, required String startDate, required String endDate}) =>
      api.post('/teacher/enrollments/$id/approve', {'batchId': batchId, 'startDate': startDate, 'endDate': endDate});

  @override
  Future<void> rejectEnrollment(int id, String reason) => api.post('/teacher/enrollments/$id/reject', {'reason': reason});

  @override
  Future<List<StudentRow>> students({int? courseId}) async =>
      _list(await api.get('/teacher/students', query: {'course': ?courseId})).map(StudentRow.fromJson).toList();

  @override
  Future<void> setAccess(String studentPublicId, int courseId, {required String startDate, required String endDate, required bool accessEnabled}) =>
      api.put('/teacher/students/$studentPublicId/access/$courseId', {'startDate': startDate, 'endDate': endDate, 'accessEnabled': accessEnabled});

  @override
  Future<Map<String, dynamic>> profile() async => (await api.get('/teacher/profile')) as Map<String, dynamic>;

  @override
  Future<void> saveProfile(Map<String, dynamic> body) => api.put('/teacher/profile', body);

  @override
  Future<({String key, String url})> uploadSmall(String kind, String filePath) async {
    final r = await api.postForm('/uploads', {'kind': kind}, fileField: 'file', filePath: filePath) as Map<String, dynamic>;
    return (key: r['key'] as String, url: r['url'] as String);
  }

  @override
  Future<List<Map<String, dynamic>>> rawCourses() async => _list(await api.get('/teacher/courses'));

  @override
  Future<void> updateCourse(int id, Map<String, dynamic> body) => api.put('/teacher/courses/$id', body);

  @override
  Future<Map<String, dynamic>> courseDetail(int id) async => (await api.get('/teacher/courses/$id')) as Map<String, dynamic>;

  @override
  Future<int> createCourse(Map<String, dynamic> body) async => ((await api.post('/teacher/courses', body)) as Map<String, dynamic>)['id'] as int;

  @override
  Future<void> setCourseStatus(int id, String status) => api.post('/teacher/courses/$id/status', {'status': status});

  @override
  Future<int> duplicateCourse(int id) async => ((await api.post('/teacher/courses/$id/duplicate', {})) as Map<String, dynamic>)['id'] as int;

  @override
  Future<void> saveBatch(int courseId, {int? id, required Map<String, dynamic> body}) =>
      id == null ? api.post('/teacher/courses/$courseId/batches', body) : api.put('/teacher/batches/$id', body);

  @override
  Future<String> uploadResumable(String kind, String filePath, {void Function(double percent)? onProgress, String? uploadId, bool Function()? cancelled}) async {
    final file = File(filePath);
    final size = await file.length();
    var id = uploadId;
    var chunk = 5 * 1024 * 1024;
    var offset = 0;
    try {
      if (id == null) {
        final s = await api.post('/uploads/sessions', {'kind': kind, 'fileName': filePath.split(RegExp(r'[\/]')).last, 'totalBytes': size}) as Map<String, dynamic>;
        id = s['uploadId'] as String;
        chunk = (s['chunkSize'] ?? chunk) as int;
        offset = (s['receivedBytes'] ?? 0) as int;
      } else {
        offset = ((await api.get('/uploads/sessions/$id')) as Map<String, dynamic>)['receivedBytes'] as int;
      }
      final raf = await file.open();
      try {
        var failures = 0;
        while (offset < size) {
          if (cancelled?.call() ?? false) throw const UploadCancelled();
          final end = math.min(offset + chunk, size) - 1;
          await raf.setPosition(offset);
          final bytes = await raf.read(end - offset + 1);
          try {
            final r = await api.putBytes('/uploads/sessions/$id', bytes, 'bytes $offset-$end/$size') as Map<String, dynamic>;
            offset = r['receivedBytes'] as int;
            failures = 0;
            onProgress?.call(size == 0 ? 100 : math.min(100, offset / size * 100));
          } on ApiException catch (e) {
            failures++;
            if (failures > 4) throw UploadFailed(e.message, id);
            await Future<void>.delayed(Duration(milliseconds: 1500 * failures));
            offset = ((await api.get('/uploads/sessions/$id')) as Map<String, dynamic>)['receivedBytes'] as int;
          }
        }
      } finally {
        await raf.close();
      }
      final done = await api.post('/uploads/sessions/$id/complete') as Map<String, dynamic>;
      onProgress?.call(100);
      return done['key'] as String;
    } on ApiException catch (e) {
      throw UploadFailed(e.message, id);
    }
  }

  @override
  Future<Map<String, dynamic>> curriculum(int courseId) async => (await api.get('/teacher/courses/$courseId/curriculum')) as Map<String, dynamic>;

  @override
  Future<dynamic> call(String method, String path, [Object? body]) => switch (method) {
        'post' => api.post(path, body),
        'put' => api.put(path, body),
        'delete' => api.delete(path),
        _ => api.get(path),
      };

  @override
  Future<Map<String, dynamic>> importQuestions(int moduleId, String filePath) async =>
      (await api.postForm('/teacher/modules/$moduleId/questions/import', {}, fileField: 'file', filePath: filePath)) as Map<String, dynamic>;

  @override
  Future<String> downloadImportTemplate() async {
    final bytes = await api.download('/teacher/questions/import-template');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/question-import-template.xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<({String url, String token})> startDemo(int id) async {
    final lk = ((await api.post('/teacher/demo-requests/$id/start')) as Map<String, dynamic>)['livekit'] as Map<String, dynamic>;
    return (url: lk['url'] as String, token: lk['token'] as String);
  }

  @override
  Future<List<ClassProgram>> programs() async => _list(await api.get('/teacher/programs')).map(ClassProgram.fromJson).toList();

  @override
  Future<void> saveProgram({int? id, required String title, required DateTime startsAt, int? courseId, int? batchId}) {
    final body = {'title': title.trim(), 'startsAt': startsAt.toUtc().toIso8601String(), 'courseId': courseId, 'batchId': batchId};
    return id == null ? api.post('/teacher/programs', body) : api.put('/teacher/programs/$id', body);
  }

  @override
  Future<void> deleteProgram(int id) => api.delete('/teacher/programs/$id');

  @override
  Future<void> moveBatch(int enrollmentId, int batchId) => api.put('/teacher/enrollments/$enrollmentId/batch', {'batchId': batchId});

  @override
  Future<Map<String, dynamic>> studentAttendance(String studentPublicId, String month) async =>
      (await api.get('/teacher/students/$studentPublicId/attendance', query: {'month': month})) as Map<String, dynamic>;

  @override
  Future<List<LiveClass>> liveClasses() async => _list(await api.get('/teacher/live-classes')).map(LiveClass.fromJson).toList();

  @override
  Future<void> saveLiveClass({int? id, required int courseId, int? batchId, required String topic, required DateTime startsAt, required int durationMin, String? meetLink, String status = 'scheduled'}) {
    final body = {
      'courseId': courseId,
      'batchId': batchId,
      'topic': topic.trim(),
      'startsAt': startsAt.toUtc().toIso8601String(),
      'durationMin': durationMin,
      'meetLink': (meetLink == null || meetLink.trim().isEmpty) ? null : meetLink.trim(),
    };
    return id == null ? api.post('/teacher/live-classes', body) : api.put('/teacher/live-classes/$id', {...body, 'status': status});
  }

  @override
  Future<void> cancelLiveClass(int id) => api.delete('/teacher/live-classes/$id');

  @override
  Future<({String url, String token})> startLiveClass(int id) async {
    final data = await api.post('/teacher/live-classes/$id/start');
    final lk = (data as Map<String, dynamic>)['livekit'] as Map<String, dynamic>;
    return (url: lk['url'] as String, token: lk['token'] as String);
  }

  @override
  Future<void> endLiveClass(int id) => api.post('/teacher/live-classes/$id/end');

  @override
  Future<List<TeacherCourseRef>> courses() async => _list(await api.get('/teacher/courses')).map(TeacherCourseRef.fromJson).toList();

  @override
  Future<List<LiveScheduleRow>> liveSchedule(int courseId, int batchId) async =>
      _list(await api.get('/teacher/courses/$courseId/batches/$batchId/live-schedule')).map(LiveScheduleRow.fromJson).toList();

  @override
  Future<void> saveLiveSchedule(int courseId, int batchId, Map<String, DateTime> dates, {Map<String, String> links = const {}}) => api.post('/teacher/courses/$courseId/batches/$batchId/live-schedule', {
        'items': [
          for (final e in dates.entries) {'slotId': e.key, 'startsAt': e.value.toUtc().toIso8601String(), 'durationMin': 60, 'meetLink': links[e.key]},
        ],
      });

  @override
  Future<void> setMeetLink(int liveClassId, String meetLink) => api.put('/teacher/live-classes/$liveClassId/meet-link', {'meetLink': meetLink});

  @override
  Future<String> generateMeetLink({required String topic, required DateTime startsAt, required int durationMin}) async {
    final r = await api.post('/teacher/live-classes/meet-link/generate', {'topic': topic.trim(), 'startsAt': startsAt.toUtc().toIso8601String(), 'durationMin': durationMin}) as Map<String, dynamic>;
    return r['meetLink'] as String;
  }

  @override
  Future<void> generateClassLink(int liveClassId) => api.post('/teacher/live-classes/$liveClassId/meet-link/generate');

  @override
  Future<List<AttendanceRow>> attendance(int liveClassId) async =>
      _list(await api.get('/teacher/live-classes/$liveClassId/attendance')).map(AttendanceRow.fromJson).toList();

  @override
  Future<void> saveAttendance(int liveClassId, List<AttendanceRow> rows) => api.put('/teacher/live-classes/$liveClassId/attendance', {
        'records': rows.map((r) => {'studentPublicId': r.studentPublicId, 'present': r.present == true}).toList(),
      });

  @override
  Future<List<Doubt>> doubts({String? status}) async =>
      _list(await api.get('/teacher/doubts', query: {'status': ?status})).map(Doubt.fromJson).toList();

  @override
  Future<void> replyDoubt(int id, String reply) => api.post('/teacher/doubts/$id/reply', {'reply': reply});
}

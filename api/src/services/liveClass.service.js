const { query, one, T } = require('../db/query');
const { withTransaction } = require('../db/tx');
const meet = require('../providers/meet');
const zoom = require('../providers/zoom');
const livekit = require('../providers/livekit');
const recording = require('../providers/recording');
const logger = require('../utils/logger');
const { config } = require('../config/env');
const { notify, notifyMany } = require('./notification.service');
const { owned } = require('./ownership');
const { forBatchSql } = require('./liveSlots');
const { clock } = require('../utils/clock');
const { tokenTtlSec, END_GRACE_MIN } = require('../domain/liveLesson');
const { text } = require('../utils/validate');
const { badRequest, notFound, conflict } = require('../utils/APIError');

const istParts = (d) => {
  const x = new Date(new Date(d).getTime() + 330 * 60000).toISOString();
  return { date: x.slice(0, 10), time: x.slice(11, 16) };
};

const out = (r) => ({
  id: r.live_class_id,
  course: { id: r.course_id, title: r.course_title },
  batch: r.batch_id ? { id: r.batch_id, name: r.batch_name } : null,
  topic: r.topic,
  startsAt: r.starts_at,
  durationMin: r.duration_min,
  meetLink: r.meet_link || null,
  needsMeetLink: !r.meet_link && ['scheduled', 'live'].includes(r.status),
  status: r.status,
});

// The teacher adds or changes the Meet link of a class (standalone or live lesson).
async function setMeetLink(id, teacherId, body) {
  await get(id, teacherId);
  const link = String((body && body.meetLink) || '').trim();
  if (!meet.isLiveLink(link)) throw badRequest('Enter a Google Meet link like https://meet.google.com/abc-defg-hij or a Zoom link like https://zoom.us/j/81234567890', 'INVALID_MEET_LINK');
  await query('UPDATE dbo.live_classes SET meet_link = @l WHERE live_class_id = @id',{ l: T.varchar(link, 300), id: T.int(Number(id)) });
  return out(await get(id));
}

// Asks Google for a Meet link where the teacher is co-host (joins directly, admits students). Conflict errors tell the teacher what to do.
async function makeLink({ title, start, durationMin }, teacherId, { meetOnly = false } = {}) {
  if (!meet.createsRealLinks()) throw conflict('Automatic Meet links are not set up. Paste a link instead.', 'MEET_GENERATE_UNAVAILABLE');
  // Demo requests only accept Google Meet links, so a Zoom meeting or LiveKit room would be refused on save and left unused.
  if (meetOnly && process.env.MEET_PROVIDER !== 'google') throw conflict('Demo links are Google Meet links. Paste one instead.', 'MEET_GENERATE_UNAVAILABLE');
  // Google makes the teacher a co-host by email; Zoom and LiveKit do not need the teacher's email.
  let hostEmail;
  if (process.env.MEET_PROVIDER === 'google') {
    const host = await one('SELECT email FROM dbo.users WHERE user_id = @u', { u: T.int(teacherId) });
    if (!host || !host.email) throw conflict('Add your Google email in your profile first, or paste a link.', 'MEET_TEACHER_EMAIL_MISSING');
    hostEmail = host.email;
  }
  const link = await meet.createLink({ title, start, durationMin, hostEmail });
  if (!link) throw conflict('Could not create a Meet link. Try again or paste one.', 'MEET_GENERATE_FAILED');
  return link;
}

// "Generate link" in the schedule form: nothing is saved, the link comes back to fill the field.
async function generateLinkPreview(b, teacherId) {
  const topic = text(b && b.topic, 'topic', { max: 200 });
  const start = new Date(b && b.startsAt);
  if (!b || !b.startsAt || Number.isNaN(start.getTime())) throw badRequest('startsAt: choose a date and time');
  const durationMin = b.durationMin ? Number(b.durationMin) : 60;
  if (!Number.isInteger(durationMin) || durationMin < 5 || durationMin > 600) throw badRequest('durationMin: 5 to 600 minutes');
  return { meetLink: await makeLink({ title: topic, start, durationMin }, teacherId, { meetOnly: b.purpose === 'demo' }) };
}

// "Generate link" on a saved class that has no link yet.
async function generateMeetLink(id, teacherId) {
  const lc = await get(id, teacherId);
  if (lc.meet_link) throw conflict('This class already has a Meet link', 'MEET_LINK_EXISTS');
  const link = await makeLink({ title: lc.topic, start: lc.starts_at, durationMin: lc.duration_min }, teacherId);
  await query('UPDATE dbo.live_classes SET meet_link = @l WHERE live_class_id = @id AND meet_link IS NULL', { l: T.varchar(link, 300), id: T.int(Number(id)) });
  return out(await get(id));
}

// "Start class". Zoom: the host start URL, which expires, so it is fetched on every call and never stored.
// LiveKit: a host (room admin) token for this class's room, to open the class inside the page.
async function startUrl(id, teacherId) {
  const lc = await get(id, teacherId);
  if (livekit.isLiveKitLink(lc.meet_link)) {
    try {
      const me = await one('SELECT name FROM dbo.users WHERE user_id = @u', { u: T.int(teacherId) });
      return { livekit: await livekit.connection({ link: lc.meet_link, identity: `teacher-${teacherId}`, name: (me && me.name) || 'Teacher', role: 'teacher', ttlSec: tokenTtlSec({ startsAt: lc.starts_at, durationMin: lc.duration_min }, clock.now()) }) };
    } catch (err) {
      logger.warn({ event: 'livekit_start_unavailable', err: err.message });
      throw conflict('LiveKit is not set up. Try again later.', 'START_UNAVAILABLE');
    }
  }
  if (!meet.isZoomLink(lc.meet_link)) throw conflict('This class is not a Zoom or LiveKit class', 'NOT_A_ZOOM_CLASS');
  const url = await zoom.getStartUrl(zoom.parseJoinUrl(lc.meet_link).meetingNumber);
  if (!url) throw conflict('Could not get the start link from Zoom. Try again.', 'START_UNAVAILABLE');
  return { startUrl: url };
}

// Stops the recording of a class so the file is finished before the room closes. A failure is only logged: the class must still end.
async function stopRecordingQuietly(lc) {
  if (!lc.recording_egress_id) return;
  try {
    await recording.stop(lc.recording_egress_id);
  } catch (err) {
    logger.warn({ event: 'recording_stop_failed', err: err.message });
  }
}

// Called by the page once the teacher is in the room: starts recording it. One recording per class (a failed one is retried).
// It never blocks the class: when recording is not set up or fails to start the answer is still "unavailable", not an error.
async function startRecording(id, teacherId) {
  const lc = await get(id, teacherId);
  if (!livekit.isLiveKitLink(lc.meet_link)) throw conflict('This class is not a LiveKit class', 'NOT_A_LIVEKIT_CLASS');
  if (!recording.isConfigured()) return { status: 'unavailable' };
  try {
    if (lc.recording_egress_id && (await recording.status(lc.recording_egress_id)) !== 'failed') return { status: 'recording' };
    const key = recording.keyFor({ teacherId, classId: Number(id), now: clock.now() });
    const egressId = await recording.start({ link: lc.meet_link, key });
    await query('UPDATE dbo.live_classes SET recording_egress_id = @e, recording_key = @k WHERE live_class_id = @id', { e: T.varchar(egressId, 100), k: T.varchar(key, 300), id: T.int(Number(id)) });
    return { status: 'recording' };
  } catch (err) {
    logger.warn({ event: 'recording_start_failed', err: err.message });
    return { status: 'unavailable' };
  }
}

// The state of my class's recording, and a signed download link once it is ready. Only the owning teacher can ask.
async function recordingInfo(id, teacherId) {
  const lc = await get(id, teacherId);
  if (!lc.recording_egress_id || !recording.isConfigured()) return { status: 'none' };
  let status;
  try {
    status = await recording.status(lc.recording_egress_id);
  } catch (err) {
    logger.warn({ event: 'recording_status_failed', err: err.message });
    return { status: 'processing' };
  }
  if (status !== 'ready') return { status };
  return { status, url: await recording.downloadUrl(lc.recording_key) };
}

// "End class": closes the LiveKit room (everyone is disconnected) and completes the class, so nobody can join again.
// If LiveKit cannot close the room the class stays as it is and the teacher can try again.
async function end(id, teacherId) {
  const lc = await get(id, teacherId);
  if (!livekit.isLiveKitLink(lc.meet_link)) throw conflict('This class is not a LiveKit class', 'NOT_A_LIVEKIT_CLASS');
  await stopRecordingQuietly(lc);
  try {
    await livekit.endRoom(lc.meet_link);
  } catch (err) {
    logger.warn({ event: 'livekit_end_unavailable', err: err.message });
    throw conflict('Could not end the class. Try again.', 'END_UNAVAILABLE');
  }
  await query("UPDATE dbo.live_classes SET status = 'completed' WHERE live_class_id = @id AND status <> 'cancelled'", { id: T.int(Number(id)) });
  return out(await get(id));
}

// Scheduled job: closes the room of every LiveKit class that ended more than the grace ago and completes it.
// A LiveKit outage leaves the class as it is, so the next run tries again. Returns how many classes were closed.
async function endExpiredLiveKitRooms() {
  const due = await query(
    `SELECT live_class_id, meet_link, recording_egress_id FROM dbo.live_classes
     WHERE meet_link LIKE 'livekit:%' AND status IN ('scheduled', 'live')
       AND DATEADD(MINUTE, duration_min + @grace, starts_at) < @now`,
    { grace: T.int(END_GRACE_MIN), now: T.datetime(clock.now()) },
  );
  let closed = 0;
  for (const lc of due) {
    await stopRecordingQuietly(lc);
    try {
      await livekit.endRoom(lc.meet_link);
    } catch (err) {
      logger.warn({ event: 'livekit_auto_end_failed', err: err.message });
      continue;
    }
    await query("UPDATE dbo.live_classes SET status = 'completed' WHERE live_class_id = @id AND status IN ('scheduled', 'live')", { id: T.int(lc.live_class_id) });
    closed += 1;
  }
  return closed;
}

const SELECT = `SELECT l.*, c.title AS course_title, c.teacher_id, b.name AS batch_name FROM dbo.live_classes l
                JOIN dbo.courses c ON c.course_id = l.course_id LEFT JOIN dbo.batches b ON b.batch_id = l.batch_id`;

async function get(id, teacherId) {
  const r = await one(`${SELECT} WHERE l.live_class_id = @id`, { id: T.int(Number(id)) });
  if (!r || (teacherId && r.teacher_id !== teacherId)) throw notFound('Live class not found');
  return r;
}

// Students the class is for: approved enrollments of the course, in the batch (or every batch when batch is null).
// liveClassId: leaves out batches that have their own session of the same lesson.
async function targetStudents(courseId, batchId, tx, liveClassId = null) {
  return query(
    `SELECT u.user_id, u.public_id, u.name, u.mobile, u.whatsapp_opt_in, u.preferred_lang
     FROM dbo.enrollments e JOIN dbo.users u ON u.user_id = e.student_id
     WHERE e.course_id = @c AND e.status = 'approved' AND u.deleted_at IS NULL AND (@b IS NULL OR e.batch_id = @b)
       AND (@lc IS NULL OR EXISTS (SELECT 1 FROM dbo.live_classes l WHERE l.live_class_id = @lc AND (l.batch_id IS NOT NULL OR e.batch_id IS NULL OR ${forBatchSql('l', 'e.batch_id')})))
     ORDER BY u.name`,
    { c: T.int(courseId), b: T.int(batchId ?? null), lc: T.int(liveClassId) },
    tx,
  );
}

async function parse(teacherId, b) {
  const course = await owned('course', b.courseId, teacherId);
  let batchId = b.batchId ? Number(b.batchId) : null;
  if (batchId) {
    const batch = await one('SELECT batch_id FROM dbo.batches WHERE batch_id = @b AND course_id = @c', { b: T.int(batchId), c: T.int(course.id) });
    if (!batch) throw badRequest('Choose a batch of this course');
  } else batchId = null;
  const startsAt = new Date(b.startsAt);
  if (!b.startsAt || Number.isNaN(startsAt.getTime())) throw badRequest('startsAt: choose a date and time');
  const durationMin = b.durationMin ? Number(b.durationMin) : 60;
  if (!Number.isInteger(durationMin) || durationMin < 5 || durationMin > 600) throw badRequest('durationMin: 5 to 600 minutes');
  let meetLink = b.meetLink ? String(b.meetLink).trim() : null;
  if (meetLink && !meet.isLiveLink(meetLink)) throw badRequest('Enter a Google Meet link like https://meet.google.com/abc-defg-hij or a Zoom link like https://zoom.us/j/81234567890', 'INVALID_MEET_LINK');
  const topic = text(b.topic, 'topic', { max: 200 });
  // The link is optional. Saving never creates one: the teacher pastes it or uses "Generate link", now or later.
  return { courseId: course.id, batchId, topic, startsAt, durationMin, meetLink, status: b.status || 'scheduled' };
}

// Insert a parsed live class (from parse) and return its id. Used by standalone classes and live lessons.
async function insertLiveClass(f, tx) {
  const row = await one(
    `INSERT INTO dbo.live_classes (course_id, batch_id, topic, starts_at, duration_min, meet_link)
     OUTPUT INSERTED.live_class_id VALUES (@c, @b, @t, @s, @d, @l)`,
    { c: T.int(f.courseId), b: T.int(f.batchId), t: T.nvarchar(f.topic, 200), s: T.datetime(f.startsAt), d: T.int(f.durationMin), l: T.varchar(f.meetLink, 300) },
    tx,
  );
  return row.live_class_id;
}

// WhatsApp carries a link to the class page, never the Meet link: students get the Meet link
// in the app only during the join window (10 min before start until the end).
const appLink = (path) => `${config.webOrigin}${path}`;

// "New class" notification to the students the class is for (WhatsApp to opted-in students).
async function notifyNewClass(f, link, tx) {
  const { date, time } = istParts(f.startsAt);
  const students = await targetStudents(f.courseId, f.batchId, tx);
  const course = await one('SELECT title FROM dbo.courses WHERE course_id = @c', { c: T.int(f.courseId) }, tx);
  await notifyMany(students.map((s) => s.user_id), {
    key: 'liveClass.new',
    vars: { topic: f.topic, date, time },
    link,
    whatsapp: { key: 'wa.liveClass', template: 'live_class', vars: { topic: f.topic, course: course.title, date, time, link: appLink(link) } },
  }, tx);
}

async function create(teacherId, body) {
  const f = await parse(teacherId, body);
  if (f.startsAt <= clock.now()) throw badRequest('Choose a time in the future');
  const id = await withTransaction(async (tx) => {
    const lcId = await insertLiveClass(f, tx);
    await notifyNewClass(f, '/student/live-classes', tx);
    return lcId;
  });
  return out(await get(id));
}

async function update(id, teacherId, body) {
  const current = await get(id, teacherId);
  const f = await parse(teacherId, body);
  if (!['scheduled', 'live', 'completed', 'cancelled'].includes(f.status)) throw badRequest('status: scheduled, live, completed or cancelled');
  const lesson = await one('SELECT content_id, live_slot_id FROM dbo.contents WHERE live_class_id = @id', { id: T.int(current.live_class_id) });
  // A class that is a live lesson belongs to its module's course.
  if (lesson && f.courseId !== current.course_id) throw badRequest('This class is a lesson in a course. Move the lesson instead.', 'LIVE_LESSON_COURSE_FIXED');
  // A live lesson keeps one session per batch: the same rules as scheduling apply when its batch changes.
  if (lesson && (f.batchId ?? null) !== (current.batch_id ?? null)) {
    const live = require('./liveLesson.service');
    await live.assertBatchOpen(f.batchId);
    await withTransaction(async (tx) => {
      await live.lockSlot(lesson.live_slot_id, tx);
      await live.checkSlot({ ...lesson, title: f.topic }, f.batchId ?? null, tx, current.live_class_id);
    });
  }
  if (lesson) await require('./liveLesson.service').renameSlot(lesson, f.topic);
  await query(
    `UPDATE dbo.live_classes SET course_id = @c, batch_id = @b, topic = @t, starts_at = @s, duration_min = @d, meet_link = @l, status = @st,
       reminder_sent_at = CASE WHEN starts_at <> @s THEN NULL ELSE reminder_sent_at END,
       reminder2_sent_at = CASE WHEN starts_at <> @s THEN NULL ELSE reminder2_sent_at END WHERE live_class_id = @id`,
    { c: T.int(f.courseId), b: T.int(f.batchId), t: T.nvarchar(f.topic, 200), s: T.datetime(f.startsAt), d: T.int(f.durationMin), l: T.varchar(f.meetLink, 300), st: T.varchar(f.status, 10), id: T.int(Number(id)) },
  );
  return out(await get(id));
}

async function cancel(id, teacherId) {
  await get(id, teacherId);
  await query("UPDATE dbo.live_classes SET status = 'cancelled' WHERE live_class_id = @id", { id: T.int(Number(id)) });
  return out(await get(id));
}

async function list(teacherId, { courseId, from }) {
  const rows = await query(
    `${SELECT} WHERE c.teacher_id = @t AND (@c IS NULL OR l.course_id = @c) AND (@f IS NULL OR l.starts_at >= @f) ORDER BY l.starts_at DESC`,
    { t: T.int(teacherId), c: T.int(courseId ? Number(courseId) : null), f: T.datetime(from ? new Date(from) : null) },
  );
  return rows.map(out);
}

async function attendanceSheet(id, teacherId) {
  const lc = await get(id, teacherId);
  const students = await targetStudents(lc.course_id, lc.batch_id, undefined, lc.live_class_id);
  const marks = await query('SELECT student_id, present FROM dbo.attendance WHERE live_class_id = @id', { id: T.int(lc.live_class_id) });
  return students.map((s) => {
    const m = marks.find((x) => x.student_id === s.user_id);
    return { studentPublicId: s.public_id, name: s.name, present: m ? m.present : null };
  });
}

// records: [{ studentPublicId, present }]. Upsert; every student must be one the class is for.
async function saveAttendance(id, teacherId, records) {
  const lc = await get(id, teacherId);
  if (!Array.isArray(records) || !records.length) throw badRequest('records: mark at least one student');
  const allowed = await targetStudents(lc.course_id, lc.batch_id, undefined, lc.live_class_id);
  const byPublic = new Map(allowed.map((s) => [String(s.public_id).toLowerCase(), s.user_id]));
  const resolved = records.map((r) => ({ studentId: byPublic.get(String(r.studentPublicId).toLowerCase()), present: !!r.present }));
  if (resolved.some((r) => !r.studentId)) throw badRequest('Some students are not in this class', 'NOT_IN_CLASS');
  await withTransaction(async (tx) => {
    for (const r of resolved) {
      const updated = await query(
        'UPDATE dbo.attendance WITH (UPDLOCK, SERIALIZABLE) SET present = @p, marked_at = @now OUTPUT INSERTED.student_id WHERE live_class_id = @l AND student_id = @s',
        { p: T.bit(r.present), now: T.datetime(clock.now()), l: T.int(lc.live_class_id), s: T.int(r.studentId) },
        tx,
      );
      if (!updated.length) {
        await query('INSERT INTO dbo.attendance (live_class_id, student_id, present, marked_at) VALUES (@l, @s, @p, @now)', {
          l: T.int(lc.live_class_id), s: T.int(r.studentId), p: T.bit(r.present), now: T.datetime(clock.now()),
        }, tx);
      }
    }
  });
  return attendanceSheet(id, teacherId);
}

// Job. Standalone classes: one reminder 30 minutes before (reminder_sent_at).
// Live lessons (linked to a content row): 60 minutes before (reminder_sent_at) and 15 minutes before
// (reminder2_sent_at). A lesson already inside 15 minutes gets only the second one.
// Each reminder is claimed with a conditional UPDATE so it is sent once even if two jobs overlap.
const lessonLink = (courseId, contentId) => `/student/courses/${courseId}?lesson=${contentId}`;

async function runLiveClassReminders() {
  const now = clock.now();
  const at = (min) => T.datetime(new Date(now.getTime() + min * 60000));
  const due = await query(
    `SELECT l.*, c.title AS course_title, c.teacher_id, x.content_id FROM dbo.live_classes l
     JOIN dbo.courses c ON c.course_id = l.course_id
     LEFT JOIN dbo.contents x ON x.live_class_id = l.live_class_id
     WHERE l.status = 'scheduled' AND l.starts_at > @now AND (
       (x.content_id IS NULL AND l.reminder_sent_at IS NULL AND l.starts_at <= @in30) OR
       (x.content_id IS NOT NULL AND l.reminder2_sent_at IS NULL AND l.starts_at <= @in15) OR
       (x.content_id IS NOT NULL AND l.reminder_sent_at IS NULL AND l.starts_at <= @in60))`,
    { now: T.datetime(now), in15: at(15), in30: at(30), in60: at(60) },
  );
  let sent = 0;
  for (const lc of due) {
    const second = lc.content_id && new Date(lc.starts_at).getTime() <= now.getTime() + 15 * 60000;
    const claimSql = second
      ? `UPDATE dbo.live_classes SET reminder2_sent_at = @now, reminder_sent_at = ISNULL(reminder_sent_at, @now)
         OUTPUT INSERTED.live_class_id WHERE live_class_id = @id AND reminder2_sent_at IS NULL`
      : 'UPDATE dbo.live_classes SET reminder_sent_at = @now OUTPUT INSERTED.live_class_id WHERE live_class_id = @id AND reminder_sent_at IS NULL';
    const claimed = await query(claimSql, { now: T.datetime(now), id: T.int(lc.live_class_id) });
    if (!claimed.length) continue;
    sent += 1;
    const { date, time } = istParts(lc.starts_at);
    const students = await targetStudents(lc.course_id, lc.batch_id, undefined, lc.live_class_id);
    const link = lc.content_id ? lessonLink(lc.course_id, lc.content_id) : '/student/live-classes';
    await notifyMany(students.map((s) => s.user_id), {
      key: 'liveClass.reminder',
      vars: { topic: lc.topic, time },
      link,
      whatsapp: { key: 'wa.liveClass', template: 'live_class', vars: { topic: lc.topic, course: lc.course_title, date, time, link: appLink(link) } },
    });
    // No Meet link yet: remind the teacher to add it (in-app only).
    if (!lc.meet_link) await notify(lc.teacher_id, { key: 'liveClass.addLink', vars: { topic: lc.topic, time }, link: '/teacher/live-classes' });
  }
  return sent;
}

module.exports = {
  create, update, cancel, list, get, out, setMeetLink, generateMeetLink, generateLinkPreview, startUrl, end, endExpiredLiveKitRooms, startRecording, recordingInfo, attendanceSheet, saveAttendance, runLiveClassReminders, targetStudents,
  parse, insertLiveClass, notifyNewClass, lessonLink,
};

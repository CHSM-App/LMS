const { query, one, T } = require('../db/query');
const livekit = require('../providers/livekit');
const logger = require('../utils/logger');
const demoToken = require('../utils/demoToken');
const { config } = require('../config/env');
const { JOIN_EARLY_MIN, END_GRACE_MIN } = require('../domain/liveLesson');
const whatsapp = require('../providers/whatsapp');
const { msg } = require('../i18n/messages');
const { clock } = require('../utils/clock');
const { APIError, badRequest, notFound, conflict } = require('../utils/APIError');

// A demo has no length of its own: the room is open for this long after the start.
const DEMO_MIN = 60;
const MIN = 60 * 1000;

const urlFor = (id) => `${config().webOrigin.replace(/\/$/, '')}/demo/${demoToken.sign(id)}`;
const joinUrl = (r) => (r.meet_link && r.status === 'scheduled' ? urlFor(r.demo_request_id) : null);

const out = (r) => ({
  id: r.demo_request_id,
  course: { id: r.course_id, title: r.course_title },
  name: r.name,
  mobile: r.mobile,
  email: r.email || null,
  education: r.education,
  classStandard: r.class_standard,
  preferredTime: r.preferred_time,
  message: r.message,
  whatsappOptIn: r.whatsapp_opt_in,
  status: r.status,
  scheduledAt: r.scheduled_at,
  meetLink: r.meet_link,
  joinUrl: joinUrl(r),
  whatsappSentAt: r.whatsapp_sent_at,
  whatsappError: r.whatsapp_error,
  createdAt: r.created_at,
});

const SELECT = 'SELECT d.*, c.title AS course_title FROM dbo.demo_requests d JOIN dbo.courses c ON c.course_id = d.course_id';

async function owned(id, teacherId) {
  const r = await one(`${SELECT} WHERE d.demo_request_id = @id AND d.teacher_id = @t`, { id: T.int(Number(id)), t: T.int(teacherId) });
  if (!r) throw notFound('Request not found');
  return r;
}

async function list(teacherId, { status, courseId }) {
  const rows = await query(
    `${SELECT} WHERE d.teacher_id = @t AND (@s IS NULL OR d.status = @s) AND (@c IS NULL OR d.course_id = @c) ORDER BY d.created_at DESC`,
    { t: T.int(teacherId), s: T.varchar(status || null, 10), c: T.int(courseId ? Number(courseId) : null) },
  );
  return rows.map(out);
}

// "Generate link" in the schedule dialog: makes the room now and shows the visitor link; scheduling keeps it.
async function generateLink(id, teacherId) {
  const r = await owned(id, teacherId);
  if (['rejected', 'completed'].includes(r.status)) throw badRequest(`This request is already ${r.status}`);
  let link = r.meet_link;
  if (!livekit.isLiveKitLink(link)) {
    link = livekit.newRoomLink();
    await query('UPDATE dbo.demo_requests SET meet_link = @l WHERE demo_request_id = @id', { l: T.varchar(link, 300), id: T.int(r.demo_request_id) });
  }
  return { meetLink: link, joinUrl: urlFor(r.demo_request_id) };
}

async function schedule(id, teacherId, { scheduledAt }) {
  const r = await owned(id, teacherId);
  if (['rejected', 'completed'].includes(r.status)) throw badRequest(`This request is already ${r.status}`);
  const when = new Date(scheduledAt);
  if (!scheduledAt || Number.isNaN(when.getTime())) throw badRequest('scheduledAt: choose a date and time');
  if (when <= clock.now()) throw badRequest('Choose a time in the future');
  // Demos run in LiveKit only. The room is made on the first join, so a link costs no network call; a reschedule keeps the room.
  const link = livekit.isLiveKitLink(r.meet_link) ? r.meet_link : livekit.newRoomLink();
  await query(
    "UPDATE dbo.demo_requests SET status = 'scheduled', scheduled_at = @at, meet_link = @l, whatsapp_sent_at = NULL, whatsapp_error = NULL WHERE demo_request_id = @id",
    { at: T.datetime(when), l: T.varchar(link, 300), id: T.int(r.demo_request_id) },
  );
  return out(await owned(id, teacherId));
}

function istParts(date) {
  const ist = new Date(new Date(date).getTime() + 330 * 60000);
  return { date: ist.toISOString().slice(0, 10), time: ist.toISOString().slice(11, 16) };
}

async function sendWhatsApp(id, teacherId) {
  const r = await owned(id, teacherId);
  if (r.status !== 'scheduled' || !r.meet_link) throw badRequest('Schedule the demo first');
  const { date, time } = istParts(r.scheduled_at);
  const vars = { name: r.name, course: r.course_title, date, time, link: joinUrl(r) };
  const text = msg('en', 'wa.demo_scheduled', vars);
  const fallbackUrl = whatsapp.fallbackUrl(r.mobile, text);
  if (!r.whatsapp_opt_in) throw new APIError(409, "This student hasn't agreed to WhatsApp messages", 'WHATSAPP_NO_OPT_IN', { fallbackUrl });
  try {
    const res = await whatsapp.send(r.mobile, text, { template: 'demo_scheduled', lang: 'en', vars });
    // Link mode: nothing was sent, so don't mark it sent; the teacher opens fallbackUrl and presses Send.
    if (res && res.manual) return { ...out(r), fallbackUrl, manual: true };
  } catch (err) {
    await query('UPDATE dbo.demo_requests SET whatsapp_error = @e WHERE demo_request_id = @id', { e: T.nvarchar(String(err.message).slice(0, 300), 300), id: T.int(r.demo_request_id) });
    throw new APIError(502, 'WhatsApp message not sent. Try again.', 'WHATSAPP_FAILED', { fallbackUrl });
  }
  await query('UPDATE dbo.demo_requests SET whatsapp_sent_at = @now, whatsapp_error = NULL WHERE demo_request_id = @id', { now: T.datetime(clock.now()), id: T.int(r.demo_request_id) });
  return { ...out(await owned(id, teacherId)), fallbackUrl };
}

async function setStatus(id, teacherId, status) {
  const r = await owned(id, teacherId);
  await query('UPDATE dbo.demo_requests SET status = @s WHERE demo_request_id = @id', { s: T.varchar(status, 10), id: T.int(r.demo_request_id) });
  return out(await owned(id, teacherId));
}

const closesAt = (r) => new Date(r.scheduled_at).getTime() + (DEMO_MIN + END_GRACE_MIN) * MIN;

// Teacher: a host (room admin) token to open the demo inside the page.
async function start(id, teacherId) {
  const r = await owned(id, teacherId);
  if (r.status !== 'scheduled' || !livekit.isLiveKitLink(r.meet_link)) throw conflict('Schedule the demo first', 'DEMO_NOT_SCHEDULED');
  const ttlSec = Math.floor((closesAt(r) - clock.now().getTime()) / 1000);
  if (ttlSec <= 0) throw conflict('This demo is over', 'DEMO_OVER');
  try {
    const me = await one('SELECT name FROM dbo.users WHERE user_id = @u', { u: T.int(teacherId) });
    return { livekit: await livekit.connection({ link: r.meet_link, identity: `teacher-${teacherId}`, name: (me && me.name) || 'Teacher', role: 'teacher', ttlSec }) };
  } catch (err) {
    logger.warn({ event: 'livekit_start_unavailable', err: err.message });
    throw conflict('LiveKit is not set up. Try again later.', 'START_UNAVAILABLE');
  }
}

// Visitor (no account): the signed link from WhatsApp opens the demo room from JOIN_EARLY_MIN before the start until it is over.
// Every wrong, forged or no-longer-valid link answers the same 404, so nothing about other demos leaks.
async function guestJoin(token) {
  const id = demoToken.verify(token);
  const r = id && await one(`${SELECT} WHERE d.demo_request_id = @id`, { id: T.int(id) });
  if (!r || r.status !== 'scheduled' || !livekit.isLiveKitLink(r.meet_link)) throw notFound('This demo link is not valid');
  const now = clock.now().getTime();
  const start = new Date(r.scheduled_at).getTime();
  if (now >= closesAt(r)) throw conflict('This demo is over', 'DEMO_OVER');
  if (now < start - JOIN_EARLY_MIN * MIN) throw new APIError(409, 'This demo has not started yet', 'DEMO_NOT_OPEN', { startsAt: r.scheduled_at });
  try {
    const ttlSec = Math.floor((closesAt(r) - now) / 1000);
    const lk = await livekit.connection({ link: r.meet_link, identity: `demo-guest-${r.demo_request_id}`, name: r.name, role: 'student', ttlSec });
    return { livekit: lk, name: r.name, course: r.course_title };
  } catch (err) {
    logger.warn({ event: 'livekit_guest_unavailable', err: err.message });
    throw conflict('The live room is not available. Try again later.', 'START_UNAVAILABLE');
  }
}

module.exports = { list, schedule, generateLink, sendWhatsApp, setStatus, start, guestJoin, out, istParts };

// The Meet link is optional when scheduling. Only a real Google provider creates one automatically;
// otherwise the class waits for the teacher to add it, and nobody gets a fake link.
const { reset, closeAll, clock } = require('../../setup/helpers');
const { teacher, readyCourse, liveLessonBody } = require('../../setup/content');
const { student, activeEnrollment, one, T } = require('../../setup/operations');
const { asStudent } = require('../../setup/student');
const meet = require('../../../src/providers/meet');
const { runLiveClassReminders } = require('../../../src/services/liveClass.service');

const { query } = require('../../../src/db/query');

const MEET = 'https://meet.google.com/abc-defg-hij';
const withEmail = (t, email = 'Teacher@Gmail.com') => query('UPDATE dbo.users SET email = @e WHERE user_id = @u', { e: T.varchar(email.toLowerCase(), 160), u: T.int(t.user.user_id) });
const START = '2026-06-15T12:30:00Z';

beforeEach(async () => {
  await reset();
  clock.set(new Date('2026-06-15T10:00:00Z'));
  process.env.MEET_PROVIDER = 'console';
});
afterEach(() => jest.restoreAllMocks());
afterAll(async () => {
  clock.reset();
  await closeAll();
});

async function setup() {
  const t = await teacher();
  const c = await readyCourse(t);
  const batch = (await t.post(`/api/v1/teacher/courses/${c.courseId}/batches`, { name: 'Morning', startDate: '2026-01-01' })).body.data;
  const s = await student();
  await activeEnrollment(c.courseId, t.user.user_id, s.user_id, batch.id);
  return { t, ...c, batch, s: await asStudent(s) };
}

const schedule = (t, courseId, over = {}) => t.post('/api/v1/teacher/live-classes', { courseId, topic: 'Algebra', startsAt: START, durationMin: 60, ...over });

test('scheduling without a link saves the class with no link and no fake link', async () => {
  const { t, courseId } = await setup();
  const r = await schedule(t, courseId);
  expect(r.status).toBe(201);
  expect(r.body.data).toMatchObject({ meetLink: null, needsMeetLink: true });
});

test('a pasted link is kept as is', async () => {
  const { t, courseId } = await setup();
  const r = await schedule(t, courseId, { meetLink: MEET });
  expect(r.body.data).toMatchObject({ meetLink: MEET, needsMeetLink: false });
});

test('saving never creates a link by itself, even with the Google provider', async () => {
  const { t, courseId } = await setup();
  process.env.MEET_PROVIDER = 'google';
  const spy = jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
  const r = await schedule(t, courseId);
  expect(r.body.data).toMatchObject({ meetLink: null, needsMeetLink: true });
  expect(spy).not.toHaveBeenCalled();
});

describe('Generate link before saving (schedule form)', () => {
  const pre = (t, body) => t.post('/api/v1/teacher/live-classes/meet-link/generate', body);

  test('returns a link and saves nothing', async () => {
    const { t } = await setup();
    await withEmail(t);
    process.env.MEET_PROVIDER = 'google';
    const spy = jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
    const r = await pre(t, { topic: 'Algebra', startsAt: START, durationMin: 45 });
    expect(r.status).toBe(200);
    expect(r.body.data).toEqual({ meetLink: 'https://meet.google.com/xyz-abcd-efg' });
    expect(spy).toHaveBeenCalledWith(expect.objectContaining({ title: 'Algebra', durationMin: 45, hostEmail: 'teacher@gmail.com' }));
    expect((await t.get('/api/v1/teacher/live-classes')).body.data).toHaveLength(0);
  });

  test('needs a topic and a valid start time', async () => {
    const { t } = await setup();
    process.env.MEET_PROVIDER = 'google';
    jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
    expect((await pre(t, { startsAt: START })).status).toBe(400);
    expect((await pre(t, { topic: 'Algebra' })).status).toBe(400);
    expect((await pre(t, { topic: 'Algebra', startsAt: 'nope' })).status).toBe(400);
  });

  test('refuses when automatic links are not set up, and when Google gives none', async () => {
    const { t } = await setup();
    await withEmail(t);
    process.env.MEET_PROVIDER = 'manual';
    const off = await pre(t, { topic: 'Algebra', startsAt: START });
    expect(off.status).toBe(409);
    expect(off.body.code).toBe('MEET_GENERATE_UNAVAILABLE');
    process.env.MEET_PROVIDER = 'google';
    jest.spyOn(meet, 'createLink').mockResolvedValue(null);
    const failed = await pre(t, { topic: 'Algebra', startsAt: START });
    expect(failed.status).toBe(409);
    expect(failed.body.code).toBe('MEET_GENERATE_FAILED');
  });
});

test('the teacher adds the link later; it must be a Meet link; only the owner can', async () => {
  const { t, courseId } = await setup();
  const lc = (await schedule(t, courseId)).body.data;
  const bad = await t.put(`/api/v1/teacher/live-classes/${lc.id}/meet-link`, { meetLink: 'https://zoom.us/j/1' });
  expect(bad.status).toBe(400);
  expect(bad.body.code).toBe('INVALID_MEET_LINK');
  const other = await teacher({ name: 'Other' });
  expect((await other.put(`/api/v1/teacher/live-classes/${lc.id}/meet-link`, { meetLink: MEET })).status).toBe(404);
  const ok = await t.put(`/api/v1/teacher/live-classes/${lc.id}/meet-link`, { meetLink: MEET });
  expect(ok.status).toBe(200);
  expect(ok.body.data).toMatchObject({ meetLink: MEET, needsMeetLink: false });
});

describe('Generate link button', () => {
  const generate = (t, id) => t.post(`/api/v1/teacher/live-classes/${id}/meet-link/generate`);

  test('creates a link with the Google provider and saves it on the class', async () => {
    const { t, courseId } = await setup();
    await withEmail(t);
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'google';
    const spy = jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
    const r = await generate(t, lc.id);
    expect(r.status).toBe(200);
    expect(r.body.data).toMatchObject({ meetLink: 'https://meet.google.com/xyz-abcd-efg', needsMeetLink: false });
    expect(spy).toHaveBeenCalledWith(expect.objectContaining({ title: 'Algebra', durationMin: 60, hostEmail: 'teacher@gmail.com' }));
    const saved = (await t.get('/api/v1/teacher/live-classes')).body.data.find((x) => x.id === lc.id);
    expect(saved.meetLink).toBe('https://meet.google.com/xyz-abcd-efg');
  });

  test('only the owner can generate', async () => {
    const { t, courseId } = await setup();
    await withEmail(t);
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'google';
    jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
    expect((await generate(await teacher({ name: 'Other' }), lc.id)).status).toBe(404);
  });

  test('refuses when the class already has a link', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: MEET })).body.data;
    process.env.MEET_PROVIDER = 'google';
    const spy = jest.spyOn(meet, 'createLink');
    const r = await generate(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_LINK_EXISTS');
    expect(spy).not.toHaveBeenCalled();
  });

  test('refuses when automatic links are not set up (manual or console provider)', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'manual';
    const r = await generate(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_GENERATE_UNAVAILABLE');
  });

  test('needs the Google email of the teacher so the teacher can be co-host', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'google';
    const spy = jest.spyOn(meet, 'createLink').mockResolvedValue('https://meet.google.com/xyz-abcd-efg');
    const r = await generate(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_TEACHER_EMAIL_MISSING');
    expect(spy).not.toHaveBeenCalled();
  });

  test('reports a failure when Google gives no link, and leaves the class without one', async () => {
    const { t, courseId } = await setup();
    await withEmail(t);
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'google';
    jest.spyOn(meet, 'createLink').mockResolvedValue(null);
    const r = await generate(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_GENERATE_FAILED');
    const saved = (await t.get('/api/v1/teacher/live-classes')).body.data.find((x) => x.id === lc.id);
    expect(saved.meetLink).toBeNull();
  });
});

test('a live lesson can be created without a link and get one from the live classes page', async () => {
  const { t, moduleId } = await setup();
  const lesson = (await t.post(`/api/v1/teacher/modules/${moduleId}/contents`, liveLessonBody({ startsAt: START, meetLink: null }))).body.data;
  expect(lesson.live.meetLink).toBeNull();
  const lc = (await t.get('/api/v1/teacher/live-classes')).body.data.find((x) => x.id === lesson.live.liveClassId);
  expect(lc.needsMeetLink).toBe(true);
  expect((await t.put(`/api/v1/teacher/live-classes/${lc.id}/meet-link`, { meetLink: MEET })).status).toBe(200);
});

test('at class time without a link students wait; once added they can join', async () => {
  const { t, courseId, s } = await setup();
  const lc = (await schedule(t, courseId)).body.data;
  clock.set(new Date('2026-06-15T12:25:00Z'));
  const before = (await s.get('/api/v1/student/live-classes')).body.data[0];
  expect(before).toMatchObject({ stage: 'live', canJoin: false, waitingForLink: true });
  expect(before.meetLink).toBeUndefined();
  await t.put(`/api/v1/teacher/live-classes/${lc.id}/meet-link`, { meetLink: MEET });
  expect((await s.get('/api/v1/student/live-classes')).body.data[0]).toMatchObject({ canJoin: true, waitingForLink: false, meetLink: MEET });
});

test('the reminder asks the teacher to add a missing link, and only then', async () => {
  const { t, courseId } = await setup();
  await schedule(t, courseId, { topic: 'No link' });
  await schedule(t, courseId, { topic: 'Has link', meetLink: MEET });
  clock.set(new Date('2026-06-15T12:05:00Z')); // 25 min before
  await runLiveClassReminders();
  const asked = await one("SELECT COUNT(*) n, MAX(title) title, MAX(message) message FROM dbo.notifications WHERE user_id = @u", { u: T.int(t.user.user_id) });
  expect(asked.n).toBe(1);
  expect(asked.message).toContain('No link');
});

describe('Zoom provider', () => {
  const ZOOM = 'https://us05web.zoom.us/j/81234567890?pwd=abc';

  test('generate works for a teacher with no email on the profile (Zoom needs none)', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'zoom';
    const spy = jest.spyOn(meet, 'createLink').mockResolvedValue(ZOOM);
    const r = await t.post(`/api/v1/teacher/live-classes/${lc.id}/meet-link/generate`);
    expect(r.status).toBe(200);
    expect(r.body.data).toMatchObject({ meetLink: ZOOM, needsMeetLink: false });
    expect(spy).toHaveBeenCalledWith(expect.objectContaining({ title: 'Algebra', durationMin: 60, hostEmail: undefined }));
  });

  test('a pasted Zoom link is accepted and kept as is', async () => {
    const { t, courseId } = await setup();
    const r = await schedule(t, courseId, { meetLink: ZOOM });
    expect(r.status).toBe(201);
    expect(r.body.data).toMatchObject({ meetLink: ZOOM, needsMeetLink: false });
  });

  test('a look-alike zoom domain is rejected', async () => {
    const { t, courseId } = await setup();
    const r = await schedule(t, courseId, { meetLink: 'https://zoom.us.evil.com/j/81234567890' });
    expect(r.status).toBe(400);
    expect(r.body.code).toBe('INVALID_MEET_LINK');
  });
});

describe('Start a Zoom class as host', () => {
  const ZOOM = 'https://us05web.zoom.us/j/81234567890?pwd=abc';
  const zoom = require('../../../src/providers/zoom');
  const start = (t, id) => t.post(`/api/v1/teacher/live-classes/${id}/start`);

  test('the owner gets a fresh start url for the meeting number in the link', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: ZOOM })).body.data;
    const spy = jest.spyOn(zoom, 'getStartUrl').mockResolvedValue('https://zoom.us/s/81234567890?zak=x');
    const r = await start(t, lc.id);
    expect(r.status).toBe(200);
    expect(r.body.data).toEqual({ startUrl: 'https://zoom.us/s/81234567890?zak=x' });
    expect(spy).toHaveBeenCalledWith('81234567890');
  });

  test('another teacher cannot start it', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: ZOOM })).body.data;
    jest.spyOn(zoom, 'getStartUrl').mockResolvedValue('https://zoom.us/s/81234567890?zak=x');
    expect((await start(await teacher({ name: 'Other' }), lc.id)).status).toBe(404);
  });

  test('a Meet class answers NOT_A_ZOOM_CLASS', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: MEET })).body.data;
    const r = await start(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('NOT_A_ZOOM_CLASS');
  });

  test('a Zoom outage answers START_UNAVAILABLE', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: ZOOM })).body.data;
    jest.spyOn(zoom, 'getStartUrl').mockResolvedValue(null);
    const r = await start(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('START_UNAVAILABLE');
  });
});

describe('LiveKit provider (teacher side)', () => {
  const LK = 'livekit:lms-0123456789abcdef';
  const start = (t, id) => t.post(`/api/v1/teacher/live-classes/${id}/start`);
  const decode = (jwt) => JSON.parse(Buffer.from(jwt.split('.')[1], 'base64url').toString());
  const configure = () => {
    process.env.LIVEKIT_URL = 'wss://lms-test.livekit.cloud';
    process.env.LIVEKIT_API_KEY = 'APIkeyLK';
    process.env.LIVEKIT_API_SECRET = 'lk-secret-lk-secret-lk-secret-lk-secret-1';
  };
  afterEach(() => {
    delete process.env.LIVEKIT_URL;
    delete process.env.LIVEKIT_API_KEY;
    delete process.env.LIVEKIT_API_SECRET;
  });

  test('a pasted livekit room link is accepted', async () => {
    const { t, courseId } = await setup();
    const r = await schedule(t, courseId, { meetLink: LK });
    expect(r.status).toBe(201);
    expect(r.body.data).toMatchObject({ meetLink: LK, needsMeetLink: false });
  });

  test('generate works for a teacher with no email on the profile and saves a room link', async () => {
    configure();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId)).body.data;
    process.env.MEET_PROVIDER = 'livekit';
    const r = await t.post(`/api/v1/teacher/live-classes/${lc.id}/meet-link/generate`);
    expect(r.status).toBe(200);
    expect(r.body.data.meetLink).toMatch(/^livekit:lms-[a-f0-9]{16}$/);
  });

  test('two same-time classes of two teachers get two different rooms', async () => {
    configure();
    process.env.MEET_PROVIDER = 'livekit';
    const a = await setup();
    const b = await setup();
    const la = (await schedule(a.t, a.courseId)).body.data;
    const lb = (await schedule(b.t, b.courseId)).body.data;
    const ra = (await a.t.post(`/api/v1/teacher/live-classes/${la.id}/meet-link/generate`)).body.data.meetLink;
    const rb = (await b.t.post(`/api/v1/teacher/live-classes/${lb.id}/meet-link/generate`)).body.data.meetLink;
    expect(ra).not.toBe(rb);
  });

  test('start gives the owner a host (room admin) token for the class room', async () => {
    configure();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const r = await start(t, lc.id);
    expect(r.status).toBe(200);
    expect(Object.keys(r.body.data)).toEqual(['livekit']);
    expect(r.body.data.livekit.url).toBe('wss://lms-test.livekit.cloud');
    const claims = decode(r.body.data.livekit.token);
    expect(claims.video).toMatchObject({ room: 'lms-0123456789abcdef', roomJoin: true, roomAdmin: true });
    expect(claims.sub).toBe(`teacher-${t.user.user_id}`);
    expect(JSON.stringify(r.body)).not.toContain(process.env.LIVEKIT_API_SECRET);
  });

  test('another teacher cannot start it and gets no token', async () => {
    configure();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const r = await start(await teacher({ name: 'Other' }), lc.id);
    expect(r.status).toBe(404);
    expect(JSON.stringify(r.body)).not.toContain('token');
  });

  test('start answers START_UNAVAILABLE when LiveKit is not configured', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const r = await start(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('START_UNAVAILABLE');
  });

  test('Generate link for a demo stays Meet-only when the provider is livekit', async () => {
    configure();
    const { t } = await setup();
    process.env.MEET_PROVIDER = 'livekit';
    const spy = jest.spyOn(meet, 'createLink');
    const r = await t.post('/api/v1/teacher/live-classes/meet-link/generate', { topic: 'Demo: Maths', startsAt: START, durationMin: 30, purpose: 'demo' });
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_GENERATE_UNAVAILABLE');
    expect(spy).not.toHaveBeenCalled();
  });
});

describe('End a LiveKit class', () => {
  const LK = 'livekit:lms-0123456789abcdef';
  const livekit = require('../../../src/providers/livekit');
  const end = (t, id) => t.post(`/api/v1/teacher/live-classes/${id}/end`);
  const statusOf = async (id) => (await one('SELECT status FROM dbo.live_classes WHERE live_class_id = @id', { id: T.int(id) })).status;

  test('the owner ends it: the room is closed and the class is completed', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    const r = await end(t, lc.id);
    expect(r.status).toBe(200);
    expect(r.body.data.status).toBe('completed');
    expect(spy).toHaveBeenCalledWith(LK);
    expect(await statusOf(lc.id)).toBe('completed');
  });

  test('ending again is fine', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    await end(t, lc.id);
    expect((await end(t, lc.id)).status).toBe(200);
  });

  test('another teacher cannot end it and the room stays open', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    expect((await end(await teacher({ name: 'Other' }), lc.id)).status).toBe(404);
    expect(spy).not.toHaveBeenCalled();
    expect(await statusOf(lc.id)).toBe('scheduled');
  });

  test('a Meet class answers NOT_A_LIVEKIT_CLASS', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: MEET })).body.data;
    const r = await end(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('NOT_A_LIVEKIT_CLASS');
  });

  test('a LiveKit outage answers END_UNAVAILABLE and the class is not completed', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(livekit, 'endRoom').mockRejectedValue(new Error('unavailable'));
    const r = await end(t, lc.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('END_UNAVAILABLE');
    expect(await statusOf(lc.id)).toBe('scheduled');
  });
});

describe('Recording a LiveKit class', () => {
  const LK = 'livekit:lms-0123456789abcdef';
  const recording = require('../../../src/providers/recording');
  const livekit = require('../../../src/providers/livekit');
  const startRec = (t, id) => t.post(`/api/v1/teacher/live-classes/${id}/recording/start`);
  const getRec = (t, id) => t.get(`/api/v1/teacher/live-classes/${id}/recording`);
  const egressOf = async (id) => (await one('SELECT recording_egress_id AS e, recording_key AS k FROM dbo.live_classes WHERE live_class_id = @id', { id: T.int(id) }));
  const configured = () => jest.spyOn(recording, 'isConfigured').mockReturnValue(true);

  test('start records the room under the teacher and class and remembers the egress', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    const r = await startRec(t, lc.id);
    expect(r.status).toBe(200);
    expect(r.body.data).toEqual({ status: 'recording' });
    expect(spy).toHaveBeenCalledWith({ link: LK, key: expect.stringMatching(new RegExp(`^recordings/teacher-${t.user.user_id}/class-${lc.id}-\\d{8}-\\d{6}\\.mp4$`)) });
    const row = await egressOf(lc.id);
    expect(row.e).toBe('EG_1');
    expect(row.k).toBe(spy.mock.calls[0][0].key);
  });

  test('a second start while it records changes nothing', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    jest.spyOn(recording, 'status').mockResolvedValue('recording');
    await startRec(t, lc.id);
    const r = await startRec(t, lc.id);
    expect(r.body.data).toEqual({ status: 'recording' });
    expect(spy).toHaveBeenCalledTimes(1);
  });

  test('a failed earlier recording is started again', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(recording, 'start').mockResolvedValueOnce('EG_1').mockResolvedValueOnce('EG_2');
    jest.spyOn(recording, 'status').mockResolvedValue('failed');
    await startRec(t, lc.id);
    await startRec(t, lc.id);
    expect(spy).toHaveBeenCalledTimes(2);
    expect((await egressOf(lc.id)).e).toBe('EG_2');
  });

  test('never blocks the class: not configured or a start failure answers 200 unavailable', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    jest.spyOn(recording, 'isConfigured').mockReturnValue(false);
    expect((await startRec(t, lc.id)).body.data).toEqual({ status: 'unavailable' });
    expect(spy).not.toHaveBeenCalled();
    jest.spyOn(recording, 'isConfigured').mockReturnValue(true);
    spy.mockRejectedValue(new Error('egress down'));
    const r = await startRec(t, lc.id);
    expect(r.status).toBe(200);
    expect(r.body.data).toEqual({ status: 'unavailable' });
    expect((await egressOf(lc.id)).e).toBeNull();
  });

  test('another teacher cannot start it, and a Meet class answers NOT_A_LIVEKIT_CLASS', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const meetClass = (await schedule(t, courseId, { meetLink: MEET })).body.data;
    const spy = jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    expect((await startRec(await teacher({ name: 'Other' }), lc.id)).status).toBe(404);
    const r = await startRec(t, meetClass.id);
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('NOT_A_LIVEKIT_CLASS');
    expect(spy).not.toHaveBeenCalled();
  });

  test('get says none before a recording exists', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    expect((await getRec(t, lc.id)).body.data).toEqual({ status: 'none' });
  });

  test('get gives the owner a download link once it is ready, and no link before', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    await startRec(t, lc.id);
    const st = jest.spyOn(recording, 'status').mockResolvedValue('processing');
    const url = jest.spyOn(recording, 'downloadUrl').mockResolvedValue('https://bucket.example/signed');
    expect((await getRec(t, lc.id)).body.data).toEqual({ status: 'processing' });
    expect(url).not.toHaveBeenCalled();
    st.mockResolvedValue('ready');
    const r = await getRec(t, lc.id);
    expect(r.body.data).toEqual({ status: 'ready', url: 'https://bucket.example/signed' });
    expect(url).toHaveBeenCalledWith((await egressOf(lc.id)).k);
  });

  test('nobody else gets the recording: another teacher is refused, a student is forbidden', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    await startRec(t, lc.id);
    jest.spyOn(recording, 'status').mockResolvedValue('ready');
    const url = jest.spyOn(recording, 'downloadUrl').mockResolvedValue('https://bucket.example/signed');
    expect((await getRec(await teacher({ name: 'Other' }), lc.id)).status).toBe(404);
    const s = await asStudent(await student());
    expect([401, 403]).toContain((await s.get(`/api/v1/teacher/live-classes/${lc.id}/recording`)).status);
    expect(url).not.toHaveBeenCalled();
  });

  test('ending the class stops the recording first, and a failed stop does not keep the class open', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    await startRec(t, lc.id);
    const order = [];
    const stop = jest.spyOn(recording, 'stop').mockImplementation(async () => { order.push('stop'); throw new Error('unavailable'); });
    jest.spyOn(livekit, 'endRoom').mockImplementation(async () => { order.push('end'); return true; });
    const r = await t.post(`/api/v1/teacher/live-classes/${lc.id}/end`);
    expect(r.status).toBe(200);
    expect(stop).toHaveBeenCalledWith('EG_1');
    expect(order).toEqual(['stop', 'end']);
  });

  test('the auto end stops the recording too', async () => {
    configured();
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(recording, 'start').mockResolvedValue('EG_1');
    await startRec(t, lc.id);
    const stop = jest.spyOn(recording, 'stop').mockResolvedValue(true);
    jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    clock.set(new Date('2026-06-15T13:46:00Z'));
    const { endExpiredLiveKitRooms } = require('../../../src/services/liveClass.service');
    expect(await endExpiredLiveKitRooms()).toBe(1);
    expect(stop).toHaveBeenCalledWith('EG_1');
  });
});

describe('Auto end of LiveKit classes', () => {
  const { endExpiredLiveKitRooms } = require('../../../src/services/liveClass.service');
  const livekit = require('../../../src/providers/livekit');
  const LK = 'livekit:lms-0123456789abcdef';
  const statusOf = async (id) => (await one('SELECT status FROM dbo.live_classes WHERE live_class_id = @id', { id: T.int(id) })).status;

  // The class is 12:30 to 13:30 UTC; the grace after the end time is 15 minutes.
  test('closes the room and completes a class 15 minutes after it ended', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    const spy = jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    clock.set(new Date('2026-06-15T13:46:00Z'));
    expect(await endExpiredLiveKitRooms()).toBe(1);
    expect(spy).toHaveBeenCalledWith(LK);
    expect(await statusOf(lc.id)).toBe('completed');
  });

  test('leaves a class alone while it runs and inside the 15 minutes after it', async () => {
    const { t, courseId } = await setup();
    await schedule(t, courseId, { meetLink: LK });
    const spy = jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    clock.set(new Date('2026-06-15T13:00:00Z'));
    expect(await endExpiredLiveKitRooms()).toBe(0);
    clock.set(new Date('2026-06-15T13:44:00Z'));
    expect(await endExpiredLiveKitRooms()).toBe(0);
    expect(spy).not.toHaveBeenCalled();
  });

  test('ignores Meet classes and cancelled classes', async () => {
    const { t, courseId } = await setup();
    await schedule(t, courseId, { meetLink: MEET });
    const cancelled = (await schedule(t, courseId, { meetLink: LK })).body.data;
    await query("UPDATE dbo.live_classes SET status = 'cancelled' WHERE live_class_id = @id", { id: T.int(cancelled.id) });
    const spy = jest.spyOn(livekit, 'endRoom').mockResolvedValue(true);
    clock.set(new Date('2026-06-15T15:00:00Z'));
    expect(await endExpiredLiveKitRooms()).toBe(0);
    expect(spy).not.toHaveBeenCalled();
  });

  test('a LiveKit outage leaves the class open for the next run', async () => {
    const { t, courseId } = await setup();
    const lc = (await schedule(t, courseId, { meetLink: LK })).body.data;
    jest.spyOn(livekit, 'endRoom').mockRejectedValue(new Error('unavailable'));
    clock.set(new Date('2026-06-15T14:00:00Z'));
    expect(await endExpiredLiveKitRooms()).toBe(0);
    expect(await statusOf(lc.id)).toBe('scheduled');
  });
});

describe('Demo requests stay Meet-only', () => {
  test('Generate link for a demo answers MEET_GENERATE_UNAVAILABLE when the provider is zoom and creates no meeting', async () => {
    const { t } = await setup();
    process.env.MEET_PROVIDER = 'zoom';
    const spy = jest.spyOn(meet, 'createLink').mockResolvedValue('https://zoom.us/j/81234567890');
    const r = await t.post('/api/v1/teacher/live-classes/meet-link/generate', { topic: 'Demo: Maths', startsAt: START, durationMin: 30, purpose: 'demo' });
    expect(r.status).toBe(409);
    expect(r.body.code).toBe('MEET_GENERATE_UNAVAILABLE');
    expect(spy).not.toHaveBeenCalled();
  });
});

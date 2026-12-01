// Live demos run in LiveKit: the teacher joins from the requests page, the visitor from a public link (no account).
const { reset, closeAll, clock, app, request } = require('../../setup/helpers');
const { teacher, readyCourse } = require('../../setup/content');
const { demoRequest, query, T } = require('../../setup/operations');
const whatsapp = require('../../../src/providers/whatsapp');

const WHEN = '2099-05-01T04:30:00Z';
const decode = (jwt) => JSON.parse(Buffer.from(jwt.split('.')[1], 'base64url').toString());

beforeEach(async () => {
  await reset();
  whatsapp.clearSent();
  process.env.LIVEKIT_URL = 'wss://lms-test.livekit.cloud';
  process.env.LIVEKIT_API_KEY = 'APIkeyLK';
  process.env.LIVEKIT_API_SECRET = 'lk-secret-lk-secret-lk-secret-lk-secret-1';
});
afterEach(() => {
  clock.reset && clock.reset();
  delete process.env.LIVEKIT_URL;
  delete process.env.LIVEKIT_API_KEY;
  delete process.env.LIVEKIT_API_SECRET;
});
afterAll(closeAll);

async function setup() {
  const t = await teacher({ name: 'Suresh' });
  const { courseId } = await readyCourse(t);
  const d = await demoRequest(courseId, t.user.user_id, { name: 'Asha' });
  await query('UPDATE dbo.demo_requests SET whatsapp_opt_in = 1 WHERE demo_request_id = @id', { id: T.int(d.demo_request_id) });
  return { t, d, base: `/api/v1/teacher/demo-requests/${d.demo_request_id}` };
}
const scheduled = async (over = {}) => {
  const s = await setup();
  const r = await s.t.post(`${s.base}/schedule`, { scheduledAt: WHEN, ...over });
  return { ...s, r };
};
const tokenOf = (joinUrl) => joinUrl.split('/demo/')[1];
const guestJoin = (token) => request(app).post('/api/v1/public/demo/join').send({ token });

describe('schedule a demo', () => {
  test('creates a LiveKit room by itself and returns the public join link', async () => {
    const { r } = await scheduled();
    expect(r.status).toBe(200);
    expect(r.body.data.status).toBe('scheduled');
    expect(r.body.data.meetLink).toMatch(/^livekit:lms-[a-f0-9]{16}$/);
    expect(r.body.data.joinUrl).toMatch(/\/demo\/[A-Za-z0-9_.-]+$/);
  });

  test('rescheduling keeps the same room', async () => {
    const { t, base, r } = await scheduled();
    const again = await t.post(`${base}/schedule`, { scheduledAt: '2099-05-02T04:30:00Z' });
    expect(again.body.data.meetLink).toBe(r.body.data.meetLink);
  });

  test('a pasted Google Meet link is ignored: no Meet links for demos', async () => {
    const { r } = await scheduled({ meetLink: 'https://meet.google.com/abc-defg-hij' });
    expect(r.body.data.meetLink).toMatch(/^livekit:/);
  });

  test('a time in the past is refused', async () => {
    const { t, base } = await setup();
    expect((await t.post(`${base}/schedule`, { scheduledAt: '2020-01-01T10:00:00Z' })).status).toBe(400);
  });
});

describe('WhatsApp', () => {
  test('the message carries the public join link, never the raw room name', async () => {
    const { t, base, r } = await scheduled();
    const spy = jest.spyOn(whatsapp, 'send');
    const w = await t.post(`${base}/send-whatsapp`);
    expect(w.status).toBe(200);
    expect(spy.mock.calls[0][2].vars).toMatchObject({ name: 'Asha', date: '2099-05-01', time: '10:00', link: r.body.data.joinUrl });
    expect(spy.mock.calls[0][2].vars.link).not.toContain('livekit:');
    spy.mockRestore();
  });
});

describe('teacher starts the demo', () => {
  test('gets a host token for the demo room', async () => {
    const { t, base, r } = await scheduled();
    clock.set(new Date('2099-05-01T04:25:00Z'));
    const s = await t.post(`${base}/start`);
    expect(s.status).toBe(200);
    expect(s.body.data.livekit.url).toBe('wss://lms-test.livekit.cloud');
    const claims = decode(s.body.data.livekit.token);
    expect(claims.video).toMatchObject({ roomJoin: true, roomAdmin: true, room: r.body.data.meetLink.replace('livekit:', '') });
    expect(JSON.stringify(s.body)).not.toContain(process.env.LIVEKIT_API_SECRET);
  });

  test('an unscheduled demo cannot be started', async () => {
    const { t, base } = await setup();
    const s = await t.post(`${base}/start`);
    expect(s.status).toBe(409);
  });

  test('answers START_UNAVAILABLE when LiveKit is not configured', async () => {
    const { t, base } = await scheduled();
    delete process.env.LIVEKIT_URL;
    clock.set(new Date('2099-05-01T04:25:00Z'));
    const s = await t.post(`${base}/start`);
    expect(s.status).toBe(409);
    expect(s.body.code).toBe('START_UNAVAILABLE');
  });

  test("another teacher's demo is 404", async () => {
    const { base } = await scheduled();
    const other = await teacher({ name: 'Other' });
    expect((await other.post(`${base}/start`)).status).toBe(404);
  });
});

describe('visitor joins from the link', () => {
  test('inside the join window the visitor gets a guest token for the same room', async () => {
    const { r } = await scheduled();
    clock.set(new Date('2099-05-01T04:21:00Z')); // 9 min before
    const j = await guestJoin(tokenOf(r.body.data.joinUrl));
    expect(j.status).toBe(200);
    expect(j.body.data.livekit.url).toBe('wss://lms-test.livekit.cloud');
    const claims = decode(j.body.data.livekit.token);
    expect(claims.video.room).toBe(r.body.data.meetLink.replace('livekit:', ''));
    expect(claims.video.roomAdmin).toBeUndefined();
    expect(j.body.data.name).toBe('Asha');
  });

  test('too early: 409 DEMO_NOT_OPEN with the start time', async () => {
    const { r } = await scheduled();
    clock.set(new Date('2099-05-01T04:00:00Z'));
    const j = await guestJoin(tokenOf(r.body.data.joinUrl));
    expect(j.status).toBe(409);
    expect(j.body.code).toBe('DEMO_NOT_OPEN');
  });

  test('after the demo is over: 409 DEMO_OVER', async () => {
    const { r } = await scheduled();
    clock.set(new Date('2099-05-01T06:00:00Z'));
    const j = await guestJoin(tokenOf(r.body.data.joinUrl));
    expect(j.status).toBe(409);
    expect(j.body.code).toBe('DEMO_OVER');
  });

  test('a made-up or tampered token is 404, and nothing leaks', async () => {
    const { r } = await scheduled();
    const good = tokenOf(r.body.data.joinUrl);
    const bad = `${good.slice(0, -2)}xx`;
    for (const tok of ['nonsense', bad, '']) {
      const j = await guestJoin(tok);
      expect(j.status).toBe(404);
    }
  });

  test('a rejected demo cannot be joined', async () => {
    const { t, base, r } = await scheduled();
    await t.post(`${base}/reject`);
    clock.set(new Date('2099-05-01T04:25:00Z'));
    expect((await guestJoin(tokenOf(r.body.data.joinUrl))).status).toBe(404);
  });

  test('rescheduling invalidates the old link time window: the token follows the new time', async () => {
    const { t, base, r } = await scheduled();
    const again = await t.post(`${base}/schedule`, { scheduledAt: '2099-06-01T04:30:00Z' });
    clock.set(new Date('2099-05-01T04:25:00Z'));
    expect((await guestJoin(tokenOf(r.body.data.joinUrl))).status).toBe(409);
    clock.set(new Date('2099-06-01T04:25:00Z'));
    expect((await guestJoin(tokenOf(again.body.data.joinUrl))).status).toBe(200);
  });
});

describe('Generate link button', () => {
  test('makes the room and returns the join link before scheduling; scheduling keeps that room and link', async () => {
    const { t, base } = await setup();
    const g = await t.post(`${base}/generate-link`);
    expect(g.status).toBe(200);
    expect(g.body.data.meetLink).toMatch(/^livekit:lms-[a-f0-9]{16}$/);
    expect(g.body.data.joinUrl).toMatch(/\/demo\/\d+\.[A-Za-z0-9_-]{32}$/);
    const again = await t.post(`${base}/generate-link`);
    expect(again.body.data).toEqual(g.body.data);
    const s = await t.post(`${base}/schedule`, { scheduledAt: WHEN });
    expect(s.body.data.meetLink).toBe(g.body.data.meetLink);
    expect(s.body.data.joinUrl).toBe(g.body.data.joinUrl);
  });

  test("another teacher's demo is 404; a rejected demo is refused", async () => {
    const { t, base } = await setup();
    const other = await teacher({ name: 'Other' });
    expect((await other.post(`${base}/generate-link`)).status).toBe(404);
    await t.post(`${base}/reject`);
    expect((await t.post(`${base}/generate-link`)).status).toBe(400);
  });
});

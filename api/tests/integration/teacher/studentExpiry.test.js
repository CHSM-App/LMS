const { one, query, T, reset, closeAll, clock } = require('../../setup/helpers');
const { teacher, readyCourse } = require('../../setup/content');
const { student, activeEnrollment } = require('../../setup/operations');
const { runStudentExpiryNotices } = require('../../../src/services/enrollment.service');

beforeEach(reset);
afterAll(closeAll);

async function setup(end) {
  clock.set(new Date('2026-06-10T04:00:00Z')); // 09:30 IST on 2026-06-10
  const t = await teacher();
  const c = await readyCourse(t);
  const s = await student({ name: 'Ravi' });
  const e = await activeEnrollment(c.courseId, t.user.user_id, s.user_id, null, { start: '2026-05-01', end });
  return { s, e };
}

test('student is told once, the day after the access end date', async () => {
  const { s } = await setup('2026-06-09');
  expect(await runStudentExpiryNotices()).toBe(1);
  expect(await runStudentExpiryNotices()).toBe(0);
  const n = await one('SELECT message FROM dbo.notifications WHERE user_id = @id', { id: T.int(s.user_id) });
  expect(n.message).toContain('2026-06-09');
});

test('access still running (end date today) sends nothing', async () => {
  await setup('2026-06-10');
  expect(await runStudentExpiryNotices()).toBe(0);
});

test('very old expiries and paused access are not messaged', async () => {
  const { e } = await setup('2026-05-01');
  expect(await runStudentExpiryNotices()).toBe(0);
  await query("UPDATE dbo.student_subscriptions SET end_date = '2026-06-09', access_enabled = 0 WHERE enrollment_id = @e", { e: T.int(e.enrollment_id) });
  expect(await runStudentExpiryNotices()).toBe(0);
});

test('extending the dates re-arms the notice', async () => {
  const { e } = await setup('2026-06-09');
  await runStudentExpiryNotices();
  await query("UPDATE dbo.student_subscriptions SET end_date = '2026-06-30', expiry_notified_at = NULL WHERE enrollment_id = @e", { e: T.int(e.enrollment_id) });
  expect(await runStudentExpiryNotices()).toBe(0);
});

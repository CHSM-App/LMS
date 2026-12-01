// A new teacher gets a one-month trial subscription at once (self-registration and admin accept alike).
const { app, request, one, query, T, reset, closeAll, asUser, sendOtp } = require('../../setup/helpers');
const { todayIST } = require('../../../src/utils/clock');
const subscriptions = require('../../../src/services/teacherSubscription.service');

beforeEach(reset);
afterAll(closeAll);

async function register(mobile = '+919822222241') {
  const otp = await sendOtp(mobile, 'teacher_register');
  const body = { name: 'Trial Teacher', mobile, otp, courseName: 'Maths', subject: 'Maths', experienceYears: '5', email: 'trial@gmail.com', acceptTerms: 'true', whatsappOptIn: 'true' };
  let r = request(app).post('/api/v1/teacher-requests');
  for (const [k, v] of Object.entries(body)) r = r.field(k, v);
  return r;
}
const subsOf = (mobile) => query(
  `SELECT s.plan_type, CONVERT(varchar(10), s.start_date, 23) AS start_date, CONVERT(varchar(10), s.end_date, 23) AS end_date, s.created_by
   FROM dbo.teacher_subscriptions s JOIN dbo.users u ON u.user_id = s.teacher_id WHERE u.mobile = @m`,
  { m: T.varchar(mobile, 20) },
);

test('self-registration gives a one-month trial starting today; the teacher can publish at once', async () => {
  const res = await register();
  expect(res.status).toBe(201);
  const rows = await subsOf('+919822222241');
  expect(rows).toHaveLength(1);
  expect(rows[0]).toMatchObject({ plan_type: 'trial', start_date: todayIST(), end_date: subscriptions.planEndDate('trial', todayIST()), created_by: null });
  const u = await one("SELECT user_id FROM dbo.users WHERE mobile = '+919822222241'");
  expect((await subscriptions.currentForTeacher(u.user_id)).status).toBe('active');
});

test('the trial is one month, like the monthly plan', () => {
  expect(subscriptions.planEndDate('trial', '2026-12-01')).toBe('2026-12-31');
  expect(subscriptions.planEndDate('trial', '2026-01-31')).toBe('2026-02-28');
});

test('the teacher is told about it', async () => {
  await register();
  const u = await one("SELECT user_id FROM dbo.users WHERE mobile = '+919822222241'");
  const n = await query('SELECT message FROM dbo.notifications WHERE user_id = @u', { u: T.int(u.user_id) });
  expect(n.some((x) => /subscription/i.test(x.message))).toBe(true);
});

test('admin accepting an older pending request also gives the trial', async () => {
  const admin = await asUser({ role: 'admin' });
  const r = await one(
    `INSERT INTO dbo.teacher_requests (mobile, name, course_name, subject, experience_years)
     OUTPUT INSERTED.request_id VALUES ('+919822222251', N'Old Request', N'Class 9', N'Science', 3)`,
  );
  const res = await admin.post(`/api/v1/admin/teacher-requests/${r.request_id}/accept`);
  expect(res.status).toBe(200);
  expect((await subsOf('+919822222251'))[0]).toMatchObject({ plan_type: 'trial', created_by: admin.user.user_id });
});

test('a teacher who already has a subscription does not get a second one', async () => {
  await register();
  const u = await one("SELECT user_id FROM dbo.users WHERE mobile = '+919822222241'");
  await require('../../../src/db/tx').withTransaction((tx) => subscriptions.startTrial(u.user_id, null, tx));
  expect(await subsOf('+919822222241')).toHaveLength(1);
});

test('admin can still see a trial in the subscriptions list', async () => {
  await register();
  const admin = await asUser({ role: 'admin' });
  const list = await admin.get('/api/v1/admin/subscriptions');
  expect(list.body.data.some((s) => s.planType === 'trial' && s.status === 'active')).toBe(true);
});

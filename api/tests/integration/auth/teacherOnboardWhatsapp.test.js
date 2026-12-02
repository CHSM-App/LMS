// A new teacher gets a WhatsApp welcome (template teacher_onboard) once the account is ready.
const { app, request, reset, closeAll, sendOtp } = require('../../setup/helpers');
const whatsapp = require('../../../src/providers/whatsapp');

beforeEach(() => { reset(); whatsapp.clearSent(); });
afterAll(closeAll);

test('self-registration sends the teacher_onboard WhatsApp to an opted-in teacher', async () => {
  await reset();
  const mobile = '+919822222251';
  const otp = await sendOtp(mobile, 'teacher_register');
  const body = { name: 'Onboard Teacher', mobile, otp, courseName: 'Maths', subject: 'Maths', experienceYears: '5', email: 'onb@gmail.com', acceptTerms: 'true', whatsappOptIn: 'true' };
  let r = request(app).post('/api/v1/teacher-requests');
  for (const [k, v] of Object.entries(body)) r = r.field(k, v);
  expect((await r).status).toBe(201);
  const sent = whatsapp.sentMessages().filter((m) => m.template === 'teacher_onboard');
  expect(sent).toHaveLength(1);
  expect(sent[0].mobile).toBe(mobile);
  expect(sent[0].text).toContain('Onboard Teacher');
});

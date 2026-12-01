// The web build is served by this API with helmet's Content-Security-Policy. Without a connect-src for LiveKit the browser
// blocks the room connection ("could not establish signal connection: Failed to fetch").
const request = require('supertest');
const { createApp } = require('../../src/app');

const csp = async () => (await request(createApp()).get('/api/v1/health')).headers['content-security-policy'];
afterEach(() => { delete process.env.LIVEKIT_URL; });

test('the page may connect to the LiveKit server (https and wss) and to itself', async () => {
  process.env.LIVEKIT_URL = 'wss://lms-test.livekit.cloud';
  const directive = (await csp()).split(';').find((d) => d.startsWith('connect-src'));
  expect(directive).toBe("connect-src 'self' https://lms-test.livekit.cloud wss://lms-test.livekit.cloud");
});

test('without LiveKit configured connect-src stays the default (self only)', async () => {
  const policy = await csp();
  expect(policy.split(';').some((d) => d.startsWith('connect-src'))).toBe(false);
  expect(policy).toContain("default-src 'self'");
});

test('a malformed LIVEKIT_URL adds nothing and does not crash', async () => {
  process.env.LIVEKIT_URL = 'not a url';
  const policy = await csp();
  expect(policy.split(';').some((d) => d.startsWith('connect-src'))).toBe(false);
});

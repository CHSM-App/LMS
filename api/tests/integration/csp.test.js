// The web build is served by this API with helmet's Content-Security-Policy. Without a connect-src for LiveKit the browser
// blocks the room connection ("could not establish signal connection: Failed to fetch").
const request = require('supertest');
const { createApp } = require('../../src/app');

const csp = async () => (await request(createApp()).get('/api/v1/health')).headers['content-security-policy'];
const savedEnv = process.env.NODE_ENV;
afterEach(() => { delete process.env.LIVEKIT_URL; process.env.NODE_ENV = savedEnv; });

// A phone testing against the dev PC loads the page over plain http. "upgrade-insecure-requests" would make it fetch the
// scripts over https, which the dev server does not speak, and the page stays white. Production is always https and keeps it.
test('development does not upgrade http requests to https', async () => {
  process.env.NODE_ENV = 'development';
  expect(await csp()).not.toContain('upgrade-insecure-requests');
});

test('production keeps upgrade-insecure-requests', async () => {
  process.env.NODE_ENV = 'production';
  expect(await csp()).toContain('upgrade-insecure-requests');
});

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

// Course and lesson videos are YouTube / Vimeo / Bunny iframes (web/src/components/VideoFrame.jsx). With default-src 'self' and
// no frame-src, the browser blocks them on the deployed site (it works on the Vite dev server, which sends no CSP).
test('the page may embed YouTube, Vimeo and Bunny video players, and nothing else', async () => {
  const directive = (await csp()).split(';').find((d) => d.startsWith('frame-src'));
  expect(directive).toBe("frame-src 'self' https://www.youtube-nocookie.com https://player.vimeo.com https://iframe.mediadelivery.net");
});

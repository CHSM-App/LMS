const crypto = require('crypto');

const ENV = { ...process.env };
beforeEach(() => {
  process.env.ZOOM_SDK_KEY = 'k1';
  process.env.ZOOM_SDK_SECRET = 's1';
  jest.resetModules();
});
afterEach(() => {
  process.env = { ...ENV };
});

const decode = (part) => JSON.parse(Buffer.from(part, 'base64url').toString());

describe('Zoom Meeting SDK signature', () => {
  test('is an HS256 JWT with the sdk key, meeting number and role, signed with the sdk secret', () => {
    const { signature } = require('../../src/providers/zoom/signature');
    const now = new Date('2026-06-15T03:30:00Z');
    const token = signature({ meetingNumber: '81234567890', role: 0 }, now);
    const [h, p, s] = token.split('.');
    expect(decode(h)).toEqual({ alg: 'HS256', typ: 'JWT' });
    const nowSec = Math.floor(now.getTime() / 1000);
    const iat = nowSec - 30; // backdated 30 s so a slightly slow server clock is not rejected
    expect(decode(p)).toMatchObject({ appKey: 'k1', sdkKey: 'k1', mn: '81234567890', role: 0, iat, exp: nowSec + 7200, tokenExp: nowSec + 7200 });
    expect(s).toBe(crypto.createHmac('sha256', 's1').update(`${h}.${p}`).digest('base64url'));
  });

  test('carries the host role', () => {
    const { signature } = require('../../src/providers/zoom/signature');
    const payload = decode(signature({ meetingNumber: '81234567890', role: 1 }).split('.')[1]);
    expect(payload.role).toBe(1);
  });

  test('throws when the sdk key or secret is missing', () => {
    delete process.env.ZOOM_SDK_SECRET;
    const { signature } = require('../../src/providers/zoom/signature');
    expect(() => signature({ meetingNumber: '81234567890', role: 0 })).toThrow('Zoom SDK is not configured');
  });
});

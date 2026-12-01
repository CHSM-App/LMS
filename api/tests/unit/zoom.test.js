const { fetchMock } = require('../setup/fetchMock');

const ENV = { ...process.env };
let http;
beforeEach(() => {
  http = fetchMock();
  process.env.ZOOM_ACCOUNT_ID = 'acc-1';
  process.env.ZOOM_CLIENT_ID = 'cid';
  process.env.ZOOM_CLIENT_SECRET = 'csecret';
  jest.resetModules();
});
afterEach(() => {
  http.restore();
  process.env = { ...ENV };
});

const TOKEN = 'https://zoom.us/oauth/token';
const MEETINGS = 'https://api.zoom.us/v2/users/me/meetings';
const opts = { topic: 'Algebra', start: new Date('2026-06-15T03:30:00Z'), durationMin: 60 };

describe('Zoom meetings via Server-to-Server OAuth', () => {
  test('gets an account-credentials token with basic auth, then creates the meeting', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply(MEETINGS, 201, { join_url: 'https://us05web.zoom.us/j/81234567890?pwd=abc' });
    const zoom = require('../../src/providers/zoom');
    const link = await zoom.createMeeting(opts);
    expect(link).toBe('https://us05web.zoom.us/j/81234567890?pwd=abc');
    expect(http.calls[0].body).toMatchObject({ grant_type: 'account_credentials', account_id: 'acc-1' });
    expect(http.calls[0].headers.authorization).toBe(`Basic ${Buffer.from('cid:csecret').toString('base64')}`);
    expect(http.calls[1].headers.authorization).toBe('Bearer z-tok');
    expect(http.calls[1].body).toMatchObject({
      type: 2, topic: 'Algebra', duration: 60, start_time: '2026-06-15T03:30:00.000Z', settings: { waiting_room: false, join_before_host: true },
    });
  });

  test('caches the token for the second meeting', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply(MEETINGS, 201, { join_url: 'https://zoom.us/j/111111111' });
    http.reply(MEETINGS, 201, { join_url: 'https://zoom.us/j/222222222' });
    const zoom = require('../../src/providers/zoom');
    await zoom.createMeeting(opts);
    await zoom.createMeeting(opts);
    expect(http.calls.filter((c) => c.url.startsWith(TOKEN))).toHaveLength(1);
  });

  test('returns null when the token call fails', async () => {
    http.reply(TOKEN, 401, { reason: 'Invalid client_id or client_secret' });
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.createMeeting(opts)).resolves.toBeNull();
  });

  test('returns null when meeting creation fails', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply(MEETINGS, 500, {});
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.createMeeting(opts)).resolves.toBeNull();
  });

  test('returns null when the credentials are not configured', async () => {
    delete process.env.ZOOM_ACCOUNT_ID;
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.createMeeting(opts)).resolves.toBeNull();
  });

  test('getStartUrl returns start_url of the meeting', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply('https://api.zoom.us/v2/meetings/81234567890', 200, { start_url: 'https://zoom.us/s/81234567890?zak=x' });
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.getStartUrl('81234567890')).resolves.toBe('https://zoom.us/s/81234567890?zak=x');
  });
});

describe('Zoom join URL', () => {
  test('parseJoinUrl reads the meeting number and the passcode', () => {
    const { parseJoinUrl } = require('../../src/providers/zoom');
    expect(parseJoinUrl('https://us05web.zoom.us/j/81234567890?pwd=abc.DEF-1')).toEqual({ meetingNumber: '81234567890', passcode: 'abc.DEF-1' });
  });

  test('the passcode is an empty string without pwd', () => {
    const { parseJoinUrl } = require('../../src/providers/zoom');
    expect(parseJoinUrl('https://zoom.us/j/81234567890')).toEqual({ meetingNumber: '81234567890', passcode: '' });
  });
});

describe('Zoom plain passcode', () => {
  test('getPasscode returns the plain password of the meeting (the join url only carries the encrypted one)', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply('https://api.zoom.us/v2/meetings/81234567890', 200, { password: 'a1B2c3', encrypted_password: 'enc.xyz' });
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.getPasscode('81234567890')).resolves.toBe('a1B2c3');
  });

  test('getPasscode returns null when Zoom fails', async () => {
    http.reply(TOKEN, 200, { access_token: 'z-tok', expires_in: 3600 });
    http.reply('https://api.zoom.us/v2/meetings/81234567890', 404, {});
    const zoom = require('../../src/providers/zoom');
    await expect(zoom.getPasscode('81234567890')).resolves.toBeNull();
  });
});

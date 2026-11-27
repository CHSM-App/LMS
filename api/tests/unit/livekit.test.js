const crypto = require('crypto');

const ENV = { ...process.env };
beforeEach(() => {
  process.env.LIVEKIT_URL = 'wss://lms-test.livekit.cloud';
  process.env.LIVEKIT_API_KEY = 'APIkey1';
  process.env.LIVEKIT_API_SECRET = 'secret-one-secret-one-secret-one-1234';
  jest.resetModules();
});
afterEach(() => {
  process.env = { ...ENV };
});

const decode = (part) => JSON.parse(Buffer.from(part, 'base64url').toString());

describe('LiveKit provider', () => {
  test('isConfigured needs the url, key and secret', () => {
    const lk = require('../../src/providers/livekit');
    expect(lk.isConfigured()).toBe(true);
    delete process.env.LIVEKIT_API_SECRET;
    expect(lk.isConfigured()).toBe(false);
  });

  test('newRoomLink makes a fresh unguessable room link and roomOf reads it back', () => {
    const lk = require('../../src/providers/livekit');
    const a = lk.newRoomLink();
    const b = lk.newRoomLink();
    expect(a).toMatch(/^livekit:lms-[a-f0-9]{16}$/);
    expect(a).not.toBe(b);
    expect(lk.roomOf(a)).toBe(a.slice('livekit:'.length));
    expect(lk.isLiveKitLink(a)).toBe(true);
    expect(lk.isLiveKitLink('livekit:other')).toBe(false);
    expect(lk.isLiveKitLink('https://meet.google.com/abc-defg-hij')).toBe(false);
  });

  test('a student token is an HS256 JWT signed with the api secret, for that one room only, without admin rights', async () => {
    const lk = require('../../src/providers/livekit');
    const link = lk.newRoomLink();
    const jwt = await lk.token({ link, identity: 'student-7', name: 'Asha', role: 'student' });
    const [h, p, s] = jwt.split('.');
    expect(decode(h).alg).toBe('HS256');
    const claims = decode(p);
    expect(claims).toMatchObject({ iss: 'APIkey1', sub: 'student-7', name: 'Asha' });
    expect(claims.video).toMatchObject({ room: lk.roomOf(link), roomJoin: true, canPublish: true, canSubscribe: true });
    expect(claims.video.roomAdmin).toBeFalsy();
    expect(claims.exp - claims.nbf).toBeGreaterThanOrEqual(4 * 60 * 60 - 60);
    expect(claims.exp - claims.nbf).toBeLessThanOrEqual(4 * 60 * 60 + 60);
    const sig = crypto.createHmac('sha256', process.env.LIVEKIT_API_SECRET).update(`${h}.${p}`).digest('base64url');
    expect(s).toBe(sig);
  });

  test('a teacher token is a room admin', async () => {
    const lk = require('../../src/providers/livekit');
    const link = lk.newRoomLink();
    const jwt = await lk.token({ link, identity: 'teacher-3', name: 'Sir', role: 'teacher' });
    expect(decode(jwt.split('.')[1]).video).toMatchObject({ room: lk.roomOf(link), roomJoin: true, roomAdmin: true, canPublish: true });
  });

  test('token refuses a link that is not a livekit room and an unknown role', async () => {
    const lk = require('../../src/providers/livekit');
    await expect(lk.token({ link: 'https://zoom.us/j/81234567890', identity: 's', name: 'x', role: 'student' })).rejects.toThrow('Not a LiveKit room');
    await expect(lk.token({ link: lk.newRoomLink(), identity: 's', name: 'x', role: 'admin' })).rejects.toThrow('Unknown LiveKit role');
  });

  test('token throws when LiveKit is not configured', async () => {
    delete process.env.LIVEKIT_API_KEY;
    const lk = require('../../src/providers/livekit');
    await expect(lk.token({ link: 'livekit:lms-0123456789abcdef', identity: 's', name: 'x', role: 'student' })).rejects.toThrow('LiveKit is not configured');
  });

  test('connection returns the websocket url and a token, and nothing else of the secret', async () => {
    const lk = require('../../src/providers/livekit');
    const link = lk.newRoomLink();
    const c = await lk.connection({ link, identity: 'student-7', name: 'Asha', role: 'student' });
    expect(Object.keys(c).sort()).toEqual(['token', 'url']);
    expect(c.url).toBe('wss://lms-test.livekit.cloud');
    expect(JSON.stringify(c)).not.toContain(process.env.LIVEKIT_API_SECRET);
  });

  test('token ttlSec shortens the lifetime of the token', async () => {
    const lk = require('../../src/providers/livekit');
    const jwt = await lk.token({ link: lk.newRoomLink(), identity: 's', name: 'x', role: 'student', ttlSec: 1800 });
    const claims = decode(jwt.split('.')[1]);
    expect(claims.exp - claims.nbf).toBe(1800);
  });

  test('token ttlSec never goes above 4 hours and never below one minute', async () => {
    const lk = require('../../src/providers/livekit');
    const long = decode((await lk.token({ link: lk.newRoomLink(), identity: 's', name: 'x', role: 'student', ttlSec: 99 * 3600 })).split('.')[1]);
    expect(long.exp - long.nbf).toBe(4 * 3600);
    const short = decode((await lk.token({ link: lk.newRoomLink(), identity: 's', name: 'x', role: 'student', ttlSec: 5 })).split('.')[1]);
    expect(short.exp - short.nbf).toBe(60);
  });

  test('endRoom closes that room on the LiveKit server and says so', async () => {
    const sdk = require('livekit-server-sdk');
    const spy = jest.spyOn(sdk.RoomServiceClient.prototype, 'deleteRoom').mockResolvedValue(undefined);
    const lk = require('../../src/providers/livekit');
    const link = lk.newRoomLink();
    await expect(lk.endRoom(link)).resolves.toBe(true);
    expect(spy).toHaveBeenCalledWith(lk.roomOf(link));
  });

  test('endRoom treats a room that no longer exists as already ended', async () => {
    const sdk = require('livekit-server-sdk');
    jest.spyOn(sdk.RoomServiceClient.prototype, 'deleteRoom').mockRejectedValue(Object.assign(new Error('requested room does not exist'), { status: 404 }));
    const lk = require('../../src/providers/livekit');
    await expect(lk.endRoom(lk.newRoomLink())).resolves.toBe(true);
  });

  test('endRoom reports a LiveKit outage by throwing, and refuses when not configured', async () => {
    const sdk = require('livekit-server-sdk');
    jest.spyOn(sdk.RoomServiceClient.prototype, 'deleteRoom').mockRejectedValue(Object.assign(new Error('unavailable'), { status: 503 }));
    const lk = require('../../src/providers/livekit');
    await expect(lk.endRoom(lk.newRoomLink())).rejects.toThrow('unavailable');
    delete process.env.LIVEKIT_API_SECRET;
    await expect(lk.endRoom('livekit:lms-0123456789abcdef')).rejects.toThrow('LiveKit is not configured');
  });
});

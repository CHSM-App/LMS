const crypto = require('crypto');

const b64url = (obj) => Buffer.from(JSON.stringify(obj)).toString('base64url');

// Zoom Meeting SDK signature: a JWT the browser hands to the SDK to join one meeting.
// role 0 = participant, 1 = host. Valid for 2 hours. The SDK secret never leaves the server.
function signature({ meetingNumber, role }, now = new Date()) {
  const key = process.env.ZOOM_SDK_KEY;
  const secret = process.env.ZOOM_SDK_SECRET;
  if (!key || !secret) throw new Error('Zoom SDK is not configured');
  const nowSec = Math.floor(now.getTime() / 1000);
  const iat = nowSec - 30; // backdated so a slightly slow server clock is not rejected
  const exp = nowSec + 2 * 60 * 60;
  const unsigned = `${b64url({ alg: 'HS256', typ: 'JWT' })}.${b64url({ appKey: key, sdkKey: key, mn: String(meetingNumber), role, iat, exp, tokenExp: exp })}`;
  return `${unsigned}.${crypto.createHmac('sha256', secret).update(unsigned).digest('base64url')}`;
}

module.exports = { signature };

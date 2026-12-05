const logger = require('../../utils/logger');

// Zoom meetings via a Server-to-Server OAuth app (ZOOM_ACCOUNT_ID, ZOOM_CLIENT_ID, ZOOM_CLIENT_SECRET).
// createMeeting() returns null whenever a meeting cannot be made, so the teacher is asked to paste a link instead.
const TOKEN_URL = 'https://zoom.us/oauth/token';
const API = 'https://api.zoom.us/v2';

let cached = null; // { token, expiresAt }

const configured = () => Boolean(process.env.ZOOM_ACCOUNT_ID && process.env.ZOOM_CLIENT_ID && process.env.ZOOM_CLIENT_SECRET);

async function accessToken() {
  if (cached && cached.expiresAt > Date.now() + 60000) return cached.token;
  const basic = Buffer.from(`${process.env.ZOOM_CLIENT_ID}:${process.env.ZOOM_CLIENT_SECRET}`).toString('base64');
  const res = await fetch(TOKEN_URL, {
    method: 'POST',
    headers: { Authorization: `Basic ${basic}`, 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'account_credentials', account_id: process.env.ZOOM_ACCOUNT_ID }).toString(),
  });
  if (!res.ok) throw new Error(`Zoom token endpoint responded ${res.status}`);
  const body = await res.json();
  cached = { token: body.access_token, expiresAt: Date.now() + (body.expires_in || 3600) * 1000 };
  return cached.token;
}

async function api(method, path, body) {
  const token = await accessToken();
  const res = await fetch(`${API}${path}`, {
    method,
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!res.ok) throw new Error(`Zoom API ${method} ${path.split('?')[0]} responded ${res.status}`);
  return res.json();
}

async function createMeeting({ topic, start, durationMin }) {
  if (!configured()) return null;
  try {
    const m = await api('POST', '/users/me/meetings', {
      topic,
      type: 2,
      start_time: new Date(start).toISOString(),
      duration: durationMin || 60,
      // One licence, many teachers: nobody has to start the meeting or admit anyone. The passcode in the link still protects it.
      settings: { waiting_room: false, join_before_host: true },
    });
    return m.join_url || null;
  } catch (err) {
    logger.warn({ event: 'zoom_link_failed', err: err.message });
    return null;
  }
}

// Start URLs expire, so they are fetched fresh and never stored.
async function getStartUrl(meetingNumber) {
  if (!configured()) return null;
  try {
    const m = await api('GET', `/meetings/${encodeURIComponent(meetingNumber)}`);
    return m.start_url || null;
  } catch (err) {
    logger.warn({ event: 'zoom_start_failed', err: err.message });
    return null;
  }
}

// The Meeting SDK wants the plain passcode; the pwd in a join URL is the encrypted one. Null when Zoom cannot say.
async function getPasscode(meetingNumber) {
  if (!configured()) return null;
  try {
    const m = await api('GET', `/meetings/${encodeURIComponent(meetingNumber)}`);
    return m.password || null;
  } catch (err) {
    logger.warn({ event: 'zoom_passcode_failed', err: err.message });
    return null;
  }
}

// "https://us05web.zoom.us/j/81234567890?pwd=abc" -> { meetingNumber: '81234567890', passcode: 'abc' }
function parseJoinUrl(url) {
  const m = /\/j\/(\d+)(?:\?pwd=([^&]+))?/.exec(String(url || ''));
  return { meetingNumber: m ? m[1] : '', passcode: m && m[2] ? m[2] : '' };
}


module.exports = { createMeeting, getStartUrl, getPasscode, parseJoinUrl };

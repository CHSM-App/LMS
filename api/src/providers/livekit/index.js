const crypto = require('crypto');

// LiveKit Cloud live classes. One room per class; the room is created by LiveKit on first join, so making a link
// needs no network call. The link stored in live_classes.meet_link is "livekit:<room name>".
// Env: LIVEKIT_URL (wss://...), LIVEKIT_API_KEY, LIVEKIT_API_SECRET. The secret never leaves the server.
const LINK_RE = /^livekit:(lms-[a-f0-9]{16})$/;
const MAX_TTL_SEC = 4 * 60 * 60;
const MIN_TTL_SEC = 60;

const isConfigured = () => Boolean(process.env.LIVEKIT_URL && process.env.LIVEKIT_API_KEY && process.env.LIVEKIT_API_SECRET);
const isLiveKitLink = (link) => LINK_RE.test(String(link || '').trim());
const newRoomLink = () => `livekit:lms-${crypto.randomBytes(8).toString('hex')}`;
const roomOf = (link) => {
  const m = LINK_RE.exec(String(link || '').trim());
  if (!m) throw new Error('Not a LiveKit room');
  return m[1];
};

// A short-lived JWT that lets one person into one room. role: 'student' | 'teacher' (teacher is room admin).
// ttlSec: how long the token works (4 hours at most, one minute at least); the class passes the time left until it ends.
async function token({ link, identity, name, role, ttlSec = MAX_TTL_SEC }) {
  if (!isConfigured()) throw new Error('LiveKit is not configured');
  const room = roomOf(link);
  if (role !== 'student' && role !== 'teacher') throw new Error('Unknown LiveKit role');
  // Loaded here so the API starts without the package being touched when LiveKit is not used.
  const { AccessToken } = require('livekit-server-sdk');
  const at = new AccessToken(process.env.LIVEKIT_API_KEY, process.env.LIVEKIT_API_SECRET, { identity, name, ttl: Math.min(MAX_TTL_SEC, Math.max(MIN_TTL_SEC, Math.floor(ttlSec))) });
  at.addGrant({ room, roomJoin: true, canPublish: true, canSubscribe: true, canPublishData: true, ...(role === 'teacher' ? { roomAdmin: true } : {}) });
  return at.toJwt();
}

// What the web page needs to join: the websocket url and the token.
async function connection(opts) {
  return { url: process.env.LIVEKIT_URL, token: await token(opts) };
}

// Closes the room: everyone in it is disconnected. A room that is already gone counts as ended.
// Any other failure (LiveKit down) throws, so the caller keeps the class open and tries again.
async function endRoom(link) {
  if (!isConfigured()) throw new Error('LiveKit is not configured');
  const room = roomOf(link);
  const { RoomServiceClient } = require('livekit-server-sdk');
  const svc = new RoomServiceClient(process.env.LIVEKIT_URL.replace(/^wss:/, 'https:').replace(/^ws:/, 'http:'), process.env.LIVEKIT_API_KEY, process.env.LIVEKIT_API_SECRET);
  try {
    await svc.deleteRoom(room);
  } catch (err) {
    if (err && (err.status === 404 || /not exist|not found/i.test(err.message || ''))) return true;
    throw err;
  }
  return true;
}

module.exports = { isConfigured, isLiveKitLink, newRoomLink, roomOf, token, connection, endRoom };

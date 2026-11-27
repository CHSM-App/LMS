const crypto = require('crypto');

// LiveKit Cloud live classes. One room per class; the room is created by LiveKit on first join, so making a link
// needs no network call. The link stored in live_classes.meet_link is "livekit:<room name>".
// Env: LIVEKIT_URL (wss://...), LIVEKIT_API_KEY, LIVEKIT_API_SECRET. The secret never leaves the server.
const LINK_RE = /^livekit:(lms-[a-f0-9]{16})$/;
const TOKEN_TTL = '4h';

const isConfigured = () => Boolean(process.env.LIVEKIT_URL && process.env.LIVEKIT_API_KEY && process.env.LIVEKIT_API_SECRET);
const isLiveKitLink = (link) => LINK_RE.test(String(link || '').trim());
const newRoomLink = () => `livekit:lms-${crypto.randomBytes(8).toString('hex')}`;
const roomOf = (link) => {
  const m = LINK_RE.exec(String(link || '').trim());
  if (!m) throw new Error('Not a LiveKit room');
  return m[1];
};

// A short-lived JWT that lets one person into one room. role: 'student' | 'teacher' (teacher is room admin).
async function token({ link, identity, name, role }) {
  if (!isConfigured()) throw new Error('LiveKit is not configured');
  const room = roomOf(link);
  if (role !== 'student' && role !== 'teacher') throw new Error('Unknown LiveKit role');
  // Loaded here so the API starts without the package being touched when LiveKit is not used.
  const { AccessToken } = require('livekit-server-sdk');
  const at = new AccessToken(process.env.LIVEKIT_API_KEY, process.env.LIVEKIT_API_SECRET, { identity, name, ttl: TOKEN_TTL });
  at.addGrant({ room, roomJoin: true, canPublish: true, canSubscribe: true, canPublishData: true, ...(role === 'teacher' ? { roomAdmin: true } : {}) });
  return at.toJwt();
}

// What the web page needs to join: the websocket url and the token.
async function connection(opts) {
  return { url: process.env.LIVEKIT_URL, token: await token(opts) };
}

module.exports = { isConfigured, isLiveKitLink, newRoomLink, roomOf, token, connection };

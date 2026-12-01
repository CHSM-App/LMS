const crypto = require('crypto');
const { config } = require('../config/env');

// The visitor's join link for a demo: "<id>.<signature>". It holds only the demo id; when the link works
// (join window) is decided from the demo's scheduled time, so rescheduling needs no new link.
const sig = (id) => crypto.createHmac('sha256', config().fileSigningSecret).update(`demo|${id}`).digest('base64url').slice(0, 32);

const sign = (id) => `${id}.${sig(id)}`;

// Returns the demo id, or null for anything that was not signed by this server.
function verify(token) {
  const m = /^(\d{1,9})\.([A-Za-z0-9_-]{32})$/.exec(String(token || ''));
  if (!m) return null;
  const a = Buffer.from(m[2]);
  const b = Buffer.from(sig(m[1]));
  return a.length === b.length && crypto.timingSafeEqual(a, b) ? Number(m[1]) : null;
}

module.exports = { sign, verify };

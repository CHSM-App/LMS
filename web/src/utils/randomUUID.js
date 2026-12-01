// Browsers hide crypto.randomUUID on pages that are not HTTPS (or localhost), e.g. http://192.168.x.x in development.
// LiveKit's chat needs it to make a message id, so without it "Send" silently does nothing.
// This adds a version 4 id maker only when the browser has none. On HTTPS the browser's own function is used.
export function ensureRandomUUID(c = globalThis.crypto) {
  if (!c || typeof c.randomUUID === 'function' || typeof c.getRandomValues !== 'function') return;
  c.randomUUID = () => {
    const b = c.getRandomValues(new Uint8Array(16));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    const h = [...b].map((x) => x.toString(16).padStart(2, '0')).join('');
    return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20)}`;
  };
}

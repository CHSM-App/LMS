// True for an https Zoom meeting link (zoom.us or a subdomain such as us05web.zoom.us).
export function isZoomLink(url) {
  try {
    const u = new URL(url);
    return u.protocol === 'https:' && (u.hostname === 'zoom.us' || u.hostname.endsWith('.zoom.us'));
  } catch (_) {
    return false;
  }
}

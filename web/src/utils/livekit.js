// True for the room link the API stores for a LiveKit class: "livekit:lms-" and 16 hex characters.
export function isLiveKitLink(link) {
  return /^livekit:lms-[a-f0-9]{16}$/.test(String(link || '').trim());
}

// A class can be started while it is scheduled or live, until its end time plus 15 minutes (the same rule as the API).
const END_GRACE_MIN = 15;
export function canStartClass({ status, startsAt, durationMin }, now = Date.now()) {
  if (status !== 'scheduled' && status !== 'live') return false;
  if (!startsAt) return false;
  return new Date(startsAt).getTime() + ((Number(durationMin) || 60) + END_GRACE_MIN) * 60000 > now;
}

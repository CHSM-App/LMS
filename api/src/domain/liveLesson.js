// Stage of a live lesson. Computed from the live class row and the clock, never stored.
const JOIN_EARLY_MIN = 10;
const MIN = 60 * 1000;
// A LiveKit class is closed this long after its end time, and its tokens stop working then.
const END_GRACE_MIN = 15;

function liveStage({ status, startsAt, durationMin, hasRecording }, now = new Date()) {
  if (status === 'cancelled') return 'cancelled';
  // A live lesson with no session yet (template row, or another batch's session shown as a placeholder).
  if (!startsAt) return 'unscheduled';
  if (hasRecording) return 'recorded';
  const start = new Date(startsAt).getTime();
  const end = start + durationMin * MIN;
  const t = now.getTime();
  if (status === 'completed' || t >= end) return 'ended';
  if (t >= start - JOIN_EARLY_MIN * MIN) return 'live';
  return 'upcoming';
}

// Seconds from now until the class end time plus the grace (used as the life of a LiveKit token).
function tokenTtlSec({ startsAt, durationMin }, now = new Date()) {
  const closes = new Date(startsAt).getTime() + (durationMin + END_GRACE_MIN) * MIN;
  return Math.floor((closes - now.getTime()) / 1000);
}

// A class can be started while it is scheduled or live and until its end time plus the grace.
// Cancelled and completed classes, and classes that are long over, can never be started again.
function canStart({ status, startsAt, durationMin }, now = new Date()) {
  if (status !== 'scheduled' && status !== 'live') return false;
  return tokenTtlSec({ startsAt, durationMin }, now) > 0;
}

module.exports = { liveStage, tokenTtlSec, canStart, JOIN_EARLY_MIN, END_GRACE_MIN };

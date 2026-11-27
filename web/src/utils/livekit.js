// True for the room link the API stores for a LiveKit class: "livekit:lms-" and 16 hex characters.
export function isLiveKitLink(link) {
  return /^livekit:lms-[a-f0-9]{16}$/.test(String(link || '').trim());
}

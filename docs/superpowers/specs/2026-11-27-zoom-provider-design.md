# Zoom as a live-class provider (design)

Status: approved by the owner in chat on 2026-11-27 ("aata code mdhe ky karayla hav te kara").
Size: a project. This is the short form; the plan holds the steps.

## Intent
One Zoom account (the LMS host) runs live classes for many teachers. Students and teachers join **inside the LMS website**, not a separate Meet window. Google Meet cannot be embedded (`x-frame-options: SAMEORIGIN`, checked 2026-11-27), which is why Zoom is being added.

## Goals
- `MEET_PROVIDER=zoom` creates a real Zoom meeting for a live class/lesson ("Generate link" button) and stores its join URL in the existing `meet_link` column.
- The join flow returns what the Zoom Meeting SDK needs (meeting number, passcode, signature, SDK key, role) so the web page can embed the meeting.
- Teacher joins as host/co-host, student as participant. Join window and automatic attendance stay exactly as in DECISIONS.md.
- Meet keeps working. The provider is chosen by env.

## Non-goals (this phase)
- Mobile (Flutter) Zoom SDK. The app keeps opening the join URL externally.
- Cloud-recording webhook and auto-attach. Needs a paid Zoom plan; it comes after the owner upgrades. Existing manual recording flow stays.
- Teacher Google Drive copy (Meet-only idea, dropped with Zoom).

## Known risks (owner informed)
- Zoom Basic: 40 min per meeting, one meeting at a time per user, no cloud recording. Testing only.
- Whether one licensed account can host several classes at the same time (alternative hosts) is unverified. Overlapping classes may need more licenses or Zoom support's confirmation.
- Developer credentials only; Production/approval is a later step.

## Approaches considered
1. **Zoom provider next to Meet, same `meet_link` column (chosen).** Smallest change: link validation is widened to accept Zoom join URLs; the join response gains a `zoom` block.
2. New `provider` and `zoom_*` columns on live classes. Cleaner data, but a migration plus changes in every query that reads `meet_link`. Not needed for a proof.
3. Replace Meet outright. Rejected: breaks demo requests and the owner's one-license Meet flow.

## Design
- `api/src/providers/zoom/index.js`: Server-to-Server OAuth (`ZOOM_ACCOUNT_ID`, `ZOOM_CLIENT_ID`, `ZOOM_CLIENT_SECRET`) -> access token (cached) -> `POST /users/me/meetings` -> `join_url`. Returns `null` on any failure (same contract as Meet, so the teacher can paste a link).
- `api/src/providers/zoom/signature.js`: Meeting SDK JWT (HS256, `ZOOM_SDK_KEY`/`ZOOM_SDK_SECRET`, role 0 participant, role 1 host).
- `api/src/providers/meet/index.js`: `isMeetLink` becomes "is a live-class link" (Meet or Zoom); `createsRealLinks` is true for `google` and `zoom`; `createLink` delegates to Zoom when `MEET_PROVIDER=zoom`.
- Join endpoints (`POST /student/live-classes/:id/join`, lesson equivalent, and a teacher join) add `zoom: { sdkKey, meetingNumber, passcode, signature, role, userName }` when the link is a Zoom URL.
- Web: `ZoomMeeting` component loads the Zoom Meeting SDK (Component View) on the class page; falls back to opening the link in a new tab if the SDK fails.
- `docs/openapi.yaml` is updated before endpoints change. Secrets only in `api/.env` (git-ignored). No colours outside `design-tokens`. UI text via i18n (en/mr/hi).

## Left to the builder
Exact SDK version and loading method on web; where the teacher's "Start class" button lives; test seams for the Zoom HTTP calls (follow the existing `http.reply` fake used in `providers.test.js`).

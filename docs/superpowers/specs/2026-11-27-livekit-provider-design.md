# LiveKit live-class provider — design

## Intent
One LiveKit Cloud project runs every teacher's live class at the same time, and the class opens inside the LMS page (no new tab). Zoom could not do this (one host = one running meeting) and Google Meet cannot be embedded.

## Goals / non-goals
- Goals: many teachers, many same-time classes on one account; student joins in a dialog on the website; teacher starts in a dialog too; attendance on Join (existing); works next to the Zoom/Meet providers (`MEET_PROVIDER=livekit`).
- Non-goals (later, separate work): Flutter mobile screen, recording to teacher, webhooks, overlap guard.
- Anti-goal: a student or teacher getting a token for a class they may not join.

## Approaches considered
1. **LiveKit Cloud + `@livekit/components-react` prebuilt UI (chosen)** — nothing to host on Windows Plesk; open source, can move to a self-hosted server later with only env changes.
2. Daily Prebuilt — simpler, closed source, more free minutes (10,000 vs 5,000). Not chosen: user picked LiveKit (open source).
3. Self-hosted LiveKit/BigBlueButton — needs a Linux VPS; not possible on the current Plesk.

## Design (my calls, correctable)
- Link stored in `live_classes.meet_link`: `livekit:lms-<16 hex>` (room name). LiveKit creates the room on first join, so creating a link makes no network call; it only needs the three env vars.
- Env: `LIVEKIT_URL` (wss://…), `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET`. Secret never logged or returned.
- Tokens (package `livekit-server-sdk`, AccessToken JWT): student = join + publish + subscribe, identity `student-<id>`; teacher = same + `roomAdmin`, identity `teacher-<id>`. TTL 4 h.
- Student: existing `POST /student/live-classes/:id/join` gains a `livekit: { url, token }` block (access checks unchanged). Teacher: existing `POST /teacher/live-classes/:id/start` returns `{ livekit: { url, token } }` for LiveKit classes (ownership check unchanged).
- Web: `LiveKitMeeting` (LiveKitRoom + VideoConference) inside the same Modal; `JoinLiveButton` and `StartClassButton` branch on a livekit link. On failure the dialog shows a message (no external link exists).
- Colours: LiveKit's stylesheet is dark; map its `--lk-*` variables to design tokens only (light theme). Text through i18n (en/mr/hi).
- openapi.yaml updated first; TDD (Jest API, Vitest web).

## Left to the builder
Exact i18n wording, CSS variable mapping, test names.

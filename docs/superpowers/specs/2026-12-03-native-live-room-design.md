# Native LiveKit room in the mobile app (screen share)

## Why
Students and teachers want to share their screen from the phone. The live room now runs in a WebView (the website's `/live-room` page); Android WebView and Chrome for Android do not support `getDisplayMedia`, so screen share cannot work there. Video, audio and chat already work in the WebView.

## Goals
- Teacher and student can share their screen from the Android app, same rule as the website: the Share screen button is for everyone in the room (no teacher permission step).
- A native Flutter room (LiveKit Flutter SDK `livekit_client`) replaces the student WebView room: video grid, Mic, Camera, Share screen, Chat, Leave.
- Teacher can start a LiveKit class from the mobile app as host (and End class for everyone).

## Non-goals
- No change to the LiveKit server, the API token rules or the website room.
- iOS screen share (broadcast extension) is not part of this; Android only.
- Recording, hand raise, breakout rooms, per-student permission to share.

## Constraints
- `guidelines/DECISIONS.md` wins over the spec; colours only from `design-tokens/tokens.json`; UI text via l10n (en, mr, hi); TDD; `docs/openapi.yaml` stays the contract (the API already returns `{ livekit: { url, token } }`, so no API change is expected).
- Android: foreground service of type `mediaProjection` is required for screen capture.

## Approaches
1. WebView room (today): no screen share. Rejected.
2. Open the room in Chrome for Android: no screen share. Rejected.
3. **Native room with `livekit_client` (chosen, the only one that gives screen share on a phone).**

## Design
- New `LiveRoomScreen` (native) takes `{url, token, title, host}`; connects with `livekit_client`; students join with mic/camera off, teachers (host) with them on.
- Student Join (`common.dart`) opens the native room with the token from `/student/live-classes/{id}/join`; the WebView screen is removed once the native room works.
- Teacher: Start class on a live class calls `/teacher/live-classes/{id}/start`, opens the native room as host; End class calls `/end`.
- Chat uses LiveKit data messages, matching the website room.
- Android manifest: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PROJECTION`, and the screen-capture service entry the SDK needs.

## Left to the builder
Exact widget layout and chat UI (follow the design tokens), minSdk bump if the SDK needs it, and the test seam (a fake room) for widget tests.

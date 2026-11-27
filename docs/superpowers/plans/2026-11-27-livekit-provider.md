# LiveKit Provider Implementation Plan

> For agentic workers: use superpowers:executing-plans. Steps use checkboxes.

**Goal:** Live classes run on LiveKit Cloud and open inside the LMS page for students and teachers.
**Architecture:** `MEET_PROVIDER=livekit` adds a provider (room name as link, JWT tokens via `livekit-server-sdk`); the join and start endpoints return a `livekit` block; the web embeds `@livekit/components-react` in the existing dialog.
**Tech Stack:** Express, Jest, React, Vitest, `livekit-server-sdk`, `livekit-client`, `@livekit/components-react`, `@livekit/components-styles`.
**Spec:** docs/superpowers/specs/2026-11-27-livekit-provider-design.md

## Global Constraints
- Link format `livekit:lms-<16 hex>`; tokens TTL 4 h; secret never logged/returned.
- openapi.yaml first; colours from design tokens only; text via i18n en/mr/hi; TDD.

## Review Focus
- Student without access / outside join window gets no token (existing check, test it).
- Teacher of another class gets no token.
- LiveKit env missing: join must not 500; student sees the failure message.
- Demo-request Generate must not create a LiveKit link (Meet only).

### Task 1: API provider
- [ ] Tests: `api/tests/unit/livekit.test.js` (token grants student vs teacher, identity, room, TTL; not-configured throws; `roomLink()`), additions to `providers.test.js` (livekit createLink / null when unconfigured, isLiveKitLink, isLiveLink, createsRealLinks).
- [ ] Implement `api/src/providers/livekit/index.js` (`isConfigured`, `newRoomLink`, `roomOf(link)`, `token({link, identity, name, role})`, `url()`), wire in `providers/meet/index.js`, `.env.example`.
- [ ] Commit.

### Task 2: API endpoints
- [ ] openapi.yaml: `livekit` block on student join, `livekit` on teacher start.
- [ ] Tests: student join returns `livekit`, not-configured returns none (200), no access → 404/409; teacher start returns `livekit`, other teacher refused; demo Generate refused under livekit; setMeetLink accepts livekit link.
- [ ] Implement in student.service, liveClass.service (`startUrl`, `makeLink`).
- [ ] Commit.

### Task 3: Web
- [ ] Add deps. Tests (Vitest): JoinLiveButton livekit → dialog with meeting; failure → message; StartClassButton livekit → dialog.
- [ ] `LiveKitMeeting.jsx`, `utils/livekit.js`, JoinLiveButton/MeetLinkAction/TeacherDashboard branch, i18n keys, CSS token mapping.
- [ ] Commit.

### Task 4: Real test
- [ ] Smoke script: build token with real env, call LiveKit server API (list rooms) to prove keys work.
- [ ] Two-browser test with user (two teachers, same time).

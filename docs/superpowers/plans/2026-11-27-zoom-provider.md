# Zoom Live-Class Provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** With `MEET_PROVIDER=zoom`, "Generate link" makes a real Zoom meeting, students join inside the LMS web page via the Zoom Meeting SDK, and the teacher starts the class as host.

**Architecture:** A `providers/zoom` module (Server-to-Server OAuth + meeting create + SDK signature) sits next to the Meet provider. The Zoom join URL is stored in the existing `live_classes.meet_link` column. The join endpoint adds a `zoom` block when the link is a Zoom URL. The web page embeds the SDK and falls back to opening the link in a new tab.

**Tech Stack:** Node/Express + Jest (`api/`), React + Vite + Vitest (`web/`), `@zoom/meetingsdk` (web), Zoom REST API v2.

**Spec:** `docs/superpowers/specs/2026-11-27-zoom-provider-design.md`

## Global Constraints

- `docs/openapi.yaml` is updated **before** an endpoint changes (CLAUDE.md).
- TDD: failing test, then code, then commit. API tests: `cd api && npm test`; web: `cd web && npm test`.
- Response shape `{ success, data }`; API base `/api/v1`; parameterized SQL only.
- Secrets only from env: `ZOOM_ACCOUNT_ID`, `ZOOM_CLIENT_ID`, `ZOOM_CLIENT_SECRET` (Server-to-Server app), `ZOOM_SDK_KEY`, `ZOOM_SDK_SECRET` (Meeting SDK app). Never log them; never return the SDK secret. Add names (no values) to `api/.env.example`.
- UI text only through i18n (`en`, `mr`, `hi`). Colours only from `design-tokens/tokens.json`.
- Join window and automatic attendance rules are unchanged (DECISIONS.md: join only 10 min before start until the end; join marks present).
- Meet must keep working: `MEET_PROVIDER=google|manual|console` behave as today. Demo requests stay Meet-only.
- Zoom failure never blocks a teacher: `createLink` returns `null` and the teacher can paste a link.
- Mobile app and recording webhook are out of scope.

## Review Focus

- A Zoom link pasted with a `pwd` query is accepted; a link on a look-alike domain (`https://evilzoom.us/j/123`, `https://zoom.us.evil.com/j/123`) is rejected.
- Zoom token endpoint returns 4xx/5xx: `createLink` returns `null`, no exception reaches the teacher.
- The join response for a non-Zoom class has no `zoom` block and never contains the SDK secret.
- A student outside the join window gets no `zoom` block and no signature (still 409 `NOT_JOINABLE`).
- Meeting number is parsed from `/j/<digits>` even with a trailing `?pwd=`; passcode is empty string when there is no `pwd`.
- The Zoom SDK fails to load in the browser: Join still opens the link in a new tab and attendance is still marked.

---

### Task 1: Zoom API client (token + create meeting)

**Files:**
- Create: `api/src/providers/zoom/index.js`
- Test: `api/tests/unit/zoom.test.js`

**Interfaces:**
- Produces: `zoom.createMeeting({ topic: string, start: Date, durationMin: number }) -> Promise<string|null>` (join URL, `null` on any failure); `zoom.getStartUrl(meetingNumber: string) -> Promise<string|null>`.

- [ ] **Step 1: Write failing tests** in `api/tests/unit/zoom.test.js` using `fetchMock` from `../setup/fetchMock` (same `beforeEach/afterEach` env reset as `providers.test.js`). Test names and assertions:
  - `gets an account-credentials token with basic auth, then creates the meeting`: reply `https://zoom.us/oauth/token` 200 `{access_token:'z-tok', expires_in:3600}` and `https://api.zoom.us/v2/users/me/meetings` 201 `{join_url:'https://us05web.zoom.us/j/81234567890?pwd=abc'}`; expect first call body `{grant_type:'account_credentials', account_id:'acc-1'}` and `authorization` header `Basic ` + base64(`cid:csecret`); second call header `Bearer z-tok`, body `type:2`, `topic`, `duration`, `start_time` ISO, `settings.waiting_room:true`; result equals the join URL.
  - `caches the token for the second meeting` (only one token reply queued, two meetings created).
  - `returns null when the token call fails` (reply token 401).
  - `returns null when meeting create fails` (reply 500).
  - `getStartUrl returns start_url of GET /v2/meetings/:id`.
- [ ] **Step 2: Run** `cd api && npx jest tests/unit/zoom.test.js` — expect FAIL (module missing).
- [ ] **Step 3: Implement** `api/src/providers/zoom/index.js` exporting `createMeeting` and `getStartUrl`. Token URL `https://zoom.us/oauth/token`, API base `https://api.zoom.us/v2`. Cache `{token, expiresAt}` like `meet/index.js` `accessToken()`; warn through `utils/logger` with event names `zoom_link_failed` (never log secrets).
- [ ] **Step 4: Run** the same command — expect PASS.
- [ ] **Step 5: Commit** `feat(zoom): meeting create and start url via server-to-server oauth`.

### Task 2: Meeting SDK signature

**Files:**
- Create: `api/src/providers/zoom/signature.js`
- Test: `api/tests/unit/zoomSignature.test.js`

**Interfaces:**
- Produces: `signature({ meetingNumber: string, role: 0|1 }, now?: Date) -> string` (HS256 JWT).

- [ ] **Step 1: Write failing test:** with `ZOOM_SDK_KEY='k1'`, `ZOOM_SDK_SECRET='s1'`, decode the token; header `{alg:'HS256',typ:'JWT'}`; payload has `appKey:'k1'`, `sdkKey:'k1'`, `mnum:'81234567890'`, `role:0`, `tokenExp` and `exp` = now+2h (seconds), `iat`; signature verifies with HMAC-SHA256 of `s1`. Second test: role 1 is carried through. Third: throws `Error('Zoom SDK is not configured')` when key or secret is missing.
- [ ] **Step 2: Run** `npx jest tests/unit/zoomSignature.test.js` — FAIL.
- [ ] **Step 3: Implement** with Node `crypto.createHmac('sha256', secret)` and base64url, no new dependency.
- [ ] **Step 4: Run** — PASS.
- [ ] **Step 5: Commit** `feat(zoom): meeting sdk signature`.

### Task 3: Provider selection and link validation

**Files:**
- Modify: `api/src/providers/meet/index.js` (provider table, `createsRealLinks`, `isMeetLink`), `api/src/services/liveClass.service.js:33,40-46,102`, `api/.env.example`
- Test: `api/tests/unit/providers.test.js`, `api/tests/integration/teacher/operations.test.js` (follow the existing generate-link tests)

**Interfaces:**
- Consumes: `zoom.createMeeting` (Task 1).
- Produces: `meet.isLiveLink(url) -> boolean` (Meet **or** Zoom), `meet.isZoomLink(url) -> boolean`, `meet.createsRealLinks()` true for `google` and `zoom`. `meet.isMeetLink` stays Meet-only (demo requests). Zoom URL pattern: `^https://([a-z0-9-]+\.)?zoom\.us/j/\d{9,11}(\?pwd=[A-Za-z0-9._-]+)?$`.

- [ ] **Step 1: Write failing tests:** `isLiveLink accepts meet and zoom links`; `isLiveLink rejects https://evilzoom.us/j/123456789 and https://zoom.us.evil.com/j/123456789`; `isMeetLink still rejects zoom links`; `MEET_PROVIDER=zoom createLink delegates to zoom.createMeeting and returns its url`; `zoom createLink ignores hostEmail`; integration: `generate link with MEET_PROVIDER=zoom works for a teacher with no email in the profile`; `setMeetLink accepts a zoom url`.
- [ ] **Step 2: Run** the three test files — FAIL.
- [ ] **Step 3: Implement** the provider table entry `zoom: { createLink: ({title,start,durationMin}) => zoom.createMeeting({topic:title,start,durationMin}) }`; update the exports; in `liveClass.service.js` use `meet.isLiveLink` at lines 33 and 102, and in `makeLink` skip the teacher-email requirement when `MEET_PROVIDER` is `zoom`. Update the two error messages to mention Zoom as well. Document the five `ZOOM_*` names in `api/.env.example`.
- [ ] **Step 4: Run** `npm test` in `api/` — PASS, including existing Meet tests.
- [ ] **Step 5: Commit** `feat(zoom): choose zoom as live-class provider and accept zoom links`.

### Task 4: Join returns the SDK block (student) — API contract first

**Files:**
- Modify: `docs/openapi.yaml` (`/student/live-classes/{id}/join` at ~line 1510; add the `zoom` object schema), `api/src/services/student.service.js` (`joinLiveClass`, ~line 175-191; lesson join data at ~line 318), `api/src/providers/zoom/index.js` (add parser)
- Test: `api/tests/integration/student/` (follow the existing join test file; find with `grep -rl "live-classes/.*join" api/tests`)

**Interfaces:**
- Consumes: `signature` (Task 2), `meet.isZoomLink` (Task 3).
- Produces: `zoom.parseJoinUrl(url) -> { meetingNumber: string, passcode: string }`; join response `data.zoom = { sdkKey, meetingNumber, passcode, signature, role: 0, userName }` only for Zoom links, otherwise absent. `userName` is the student's display name.

- [ ] **Step 1: Update `docs/openapi.yaml`** with the optional `zoom` object in the join response.
- [ ] **Step 2: Write failing tests:** `join of a zoom class returns the zoom block with role 0 and no secret`; `join of a meet class has no zoom block`; `outside the join window still 409 NOT_JOINABLE and no signature`; unit `parseJoinUrl reads the number and pwd` and `passcode is '' without pwd`.
- [ ] **Step 3: Run** — FAIL.
- [ ] **Step 4: Implement** `parseJoinUrl` and extend `joinLiveClass` to add the block after attendance is marked. Do the same for the live-lesson join if it goes through `joinLiveClass` (it posts to the same URL in `LiveLessonPanel.jsx`).
- [ ] **Step 5: Run** `npm test` in `api/` — PASS.
- [ ] **Step 6: Commit** `feat(zoom): join returns meeting sdk credentials`.

### Task 5: Teacher starts the class as host

**Files:**
- Modify: `docs/openapi.yaml` (new `POST /teacher/live-classes/{id}/start`), `api/src/routes/teacher.routes.js` (near the other live-class routes), `api/src/services/liveClass.service.js`
- Test: `api/tests/integration/teacher/operations.test.js`

**Interfaces:**
- Consumes: `zoom.getStartUrl`, `zoom.parseJoinUrl`.
- Produces: `liveClass.startUrl(id, teacherId) -> Promise<{ startUrl: string }>`. Not stored; fetched fresh because Zoom start URLs expire.

- [ ] **Step 1: Document the endpoint in `docs/openapi.yaml`** (teacher only; 409 `NOT_A_ZOOM_CLASS`, 409 `START_UNAVAILABLE`).
- [ ] **Step 2: Write failing tests:** `owner teacher gets a startUrl`; `another teacher gets 403/404 (same as other live-class routes)`; `a meet class answers 409 NOT_A_ZOOM_CLASS`; `a Zoom API failure answers 409 START_UNAVAILABLE`.
- [ ] **Step 3: Run** — FAIL.
- [ ] **Step 4: Implement** using the existing `get(id, teacherId)` ownership check.
- [ ] **Step 5: Run** `npm test` in `api/` — PASS.
- [ ] **Step 6: Commit** `feat(zoom): teacher start-class endpoint`.

### Task 6: Student web: embedded Zoom class

**Files:**
- Create: `web/src/features/student/ZoomMeeting.jsx`
- Modify: `web/src/features/student/StudentPages.jsx:14-32` (Join), `web/src/features/student/LiveLessonPanel.jsx:4-8,32-38`, `web/src/i18n/en.json`, `mr.json`, `hi.json`, `web/package.json` (`@zoom/meetingsdk`)
- Test: `web/src/features/student/__tests__/zoomMeeting.test.jsx`, update `student.test.jsx:145-161`

**Interfaces:**
- Consumes: join response `data.zoom` (Task 4).
- Produces: `<ZoomMeeting zoom={...} fallbackUrl={string} onClose={() => void} />`. Join click: post `/join`; if the response has `zoom`, show `ZoomMeeting` in a full-width panel; otherwise (or if the SDK throws) `window.open(fallbackUrl, '_blank', 'noopener')`.

- [ ] **Step 1: Write failing tests** (mock `@zoom/meetingsdk` with `vi.mock`): `Join on a Zoom class posts /join and renders the meeting panel`; `Join on a Meet class still opens the link and posts /join` (existing assertions in `student.test.jsx` keep passing); `when the SDK init rejects, window.open is called with the link and attendance was already posted`; `closing the panel leaves the meeting`.
- [ ] **Step 2: Run** `cd web && npx vitest run src/features/student` — FAIL.
- [ ] **Step 3: Implement** `ZoomMeeting` with `ZoomMtgEmbedded.createClient()`, `init({ zoomAppRoot, language: 'en-US' })`, `join({ signature, sdkKey, meetingNumber, password, userName })`. Add i18n keys (`liveClasses.leave`, `liveClasses.zoomFailed`) in all three languages. No hard-coded colours; reuse existing classes/tokens.
- [ ] **Step 4: Run** `cd web && npm test` — PASS.
- [ ] **Step 5: Commit** `feat(zoom): embedded zoom class for students on web`.

### Task 7: Teacher web: Start class

**Files:**
- Modify: `web/src/features/teacher/ops/LiveClassesPage.jsx`, `web/src/features/teacher/ops/TeacherDashboard.jsx` (where `meetLink` is shown), i18n files
- Test: `web/src/features/teacher/ops/ops.test.jsx`

**Interfaces:**
- Consumes: `POST /teacher/live-classes/:id/start` (Task 5). Zoom links are recognised in the browser by hostname ending `zoom.us`.
- Produces: a "Start class" button for Zoom classes that opens the returned `startUrl` in a new tab; Meet classes keep their current link.

- [ ] **Step 1: Write failing tests:** `Zoom class shows Start class, click calls the start endpoint and opens startUrl`; `Meet class shows the old link`; `a 409 shows an error toast and opens nothing`.
- [ ] **Step 2: Run** `npx vitest run src/features/teacher/ops` — FAIL.
- [ ] **Step 3: Implement** the button and i18n keys (en/mr/hi).
- [ ] **Step 4: Run** `cd web && npm test` — PASS.
- [ ] **Step 5: Commit** `feat(zoom): teacher start class button`.

### Task 8: End-to-end check with real Zoom (Basic account)

**Files:** none (manual run).

- [ ] **Step 1:** In `api/.env` set `MEET_PROVIDER=zoom`; run `cd api && npm run dev` and `cd web && npm run dev`.
- [ ] **Step 2:** As a teacher, schedule a live class starting now and press "Generate link": a `https://….zoom.us/j/…` link appears.
- [ ] **Step 3:** Press "Start class" as teacher: Zoom opens as host.
- [ ] **Step 4:** In a second browser as a student of that batch press Join: the meeting appears inside the page; attendance shows present.
- [ ] **Step 5:** Tick the checkboxes in `phases/` if the live-class phase lists this, and write the result in the final message. Report anything that failed with the real error.

## Self-review notes
- Spec coverage: provider + generate link (T1, T3), signature (T2), join block (T4), teacher host start (T5), web embed + fallback (T6, T7), docs/openapi before endpoints (T4, T5), env names (T3). Mobile, recording webhook: explicitly out of scope.
- Teacher-as-host is done through Zoom's own `start_url` (fetched fresh, never stored) so the LMS account's ZAK token is never handled by this code.

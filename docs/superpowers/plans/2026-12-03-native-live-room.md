# Native LiveKit Room (Mobile) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Teacher and student can share their screen from the Android app, by running the LiveKit class in a native Flutter room instead of the WebView.

**Architecture:** A `LiveRoomScreen` built on `livekit_client` replaces the student WebView room and is also opened by the teacher as host. The room talks to LiveKit through a thin `RoomSession` interface, so widget tests use a fake and never touch WebRTC. The API is unchanged: it already returns `{ livekit: { url, token } }`.

**Tech Stack:** Flutter, `livekit_client`, Riverpod, go_router, `permission_handler`, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-03-native-live-room-design.md`

## Global Constraints

- Android only; iOS screen share is out of scope.
- Colours only from `AppTokens` (generated from `design-tokens/tokens.json`); light theme only.
- All UI text from l10n: add keys to `lib/l10n/app_en.arb`, `app_mr.arb`, `app_hi.arb`, then run `flutter gen-l10n`.
- TDD: failing test first. Commands: `cd mobile && flutter analyze && flutter test`.
- Share screen button is for everyone in the room (no teacher permission step). Students join with mic and camera off; the teacher (host) joins with them on.
- No API or `docs/openapi.yaml` change (both endpoints below already exist).

## Review Focus

- Student denies the screen-capture permission: room stays connected, button returns to "off", no crash.
- Connection fails or drops: the room shows an error with a Back action, not a blank screen.
- Student leaves with Back: the room disconnects (no sound after leaving).
- Teacher taps End class for everyone twice: `/end` is idempotent, the second call must not show an error.
- A `livekit:` class with no token (setup problem): Join opens nothing, as today.

---

### Task 1: SDK and Android setup

**Files:**
- Modify: `mobile/pubspec.yaml` (add `livekit_client`)
- Modify: `mobile/android/app/src/main/AndroidManifest.xml`
- Modify: `mobile/android/app/build.gradle.kts` (minSdk only if the SDK demands it)

**Interfaces:**
- Produces: `package:livekit_client/livekit_client.dart` importable by the app.

- [ ] **Step 1:** Add the latest stable `livekit_client` to `pubspec.yaml`; run `flutter pub get`.
- [ ] **Step 2:** Add to the manifest `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_MEDIA_PROJECTION` permissions, and the `<service android:name="de.julianassmann.flutter_background.IsolateHolderService" android:foregroundServiceType="mediaProjection" .../>` entry the SDK's screen-capture docs require (follow the installed package's README for the exact name).
- [ ] **Step 3:** Run `flutter analyze` and `flutter build apk --debug`. Expected: both succeed.
- [ ] **Step 4:** Commit `feat(mobile): add livekit_client and Android screen-capture setup`.

### Task 2: RoomSession interface and native LiveRoomScreen

**Files:**
- Create: `mobile/lib/screens/live/room_session.dart`
- Create: `mobile/lib/screens/live/live_room_screen.dart`
- Modify: `mobile/lib/l10n/app_en.arb`, `app_mr.arb`, `app_hi.arb` (keys: `liveMic`, `liveCamera`, `liveShareScreen`, `liveStopShare`, `liveChat`, `liveLeave`, `liveEndClass`, `liveConnecting`, `liveRoomFailed`)
- Test: `mobile/test/live/live_room_screen_test.dart`, `mobile/test/live/fake_room_session.dart`

**Interfaces:**
- Produces:
  - `abstract class RoomSession` with `Stream<RoomEvent2> events` (connected, disconnected, error), `Future<void> connect(String url, String token, {required bool publishMedia})`, `Future<void> setMic(bool on)`, `Future<void> setCamera(bool on)`, `Future<bool> setScreenShare(bool on)` (false if the user denied), `Future<void> sendChat(String text)`, `Stream<ChatMessage> chat`, `List<RoomTile> get tiles` (participant name, video track or null, isScreen), `Future<void> disconnect()`. A `LiveKitRoomSession` implements it with `livekit_client`.
  - `final roomSessionFactoryProvider = Provider<RoomSession Function()>(...)` (tests override it with the fake).
  - `class LiveRoomScreen extends ConsumerStatefulWidget { LiveRoomScreen({required String url, required String token, required String title, bool host = false, Future<void> Function()? onEnd}) }`

- [ ] **Step 1: Write failing widget tests** in `live_room_screen_test.dart` using `FakeRoomSession`: `test shows Mic Camera Share Chat Leave buttons`, `student joins with mic and camera off (publishMedia false), host with them on`, `tapping Share screen calls setScreenShare(true) and the button shows Stop sharing`, `permission denied (setScreenShare returns false) keeps the button on Share and shows no error`, `connect error shows the failed message and a Back button`, `Leave calls disconnect and pops`, `host sees End class and it calls onEnd then pops`.
- [ ] **Step 2:** Run `flutter test test/live/live_room_screen_test.dart`. Expected: FAIL (files missing).
- [ ] **Step 3:** Implement `RoomSession`, `LiveKitRoomSession` (publishMedia false means no auto-publish), and `LiveRoomScreen` with a video grid (screen-share tile first and larger), control bar, and a chat bottom sheet. Colours from `AppTokens`, text from `AppLocalizations`. Disconnect in `dispose`.
- [ ] **Step 4:** Add l10n keys in all three languages, run `flutter gen-l10n`.
- [ ] **Step 5:** Run the test file. Expected: PASS.
- [ ] **Step 6:** Commit `feat(mobile): native LiveKit room with screen share`.

### Task 3: Student Join opens the native room

**Files:**
- Modify: `mobile/lib/screens/student/widgets/common.dart` (`liveRoomOpenerProvider`, `joinLiveClass`)
- Modify: `mobile/lib/app_router.dart` (route `/student/live-room` builds the native screen from `extra`)
- Delete: `mobile/lib/screens/student/live_room_screen.dart` (WebView) and the `webview_flutter*` packages if nothing else uses them
- Modify: `mobile/test/student/live_lesson_test.dart`, `mobile/test/student/fake_student_repo.dart`

**Interfaces:**
- Consumes: `LiveRoomScreen` from Task 2.
- Produces: `liveRoomOpenerProvider` type becomes `Future<void> Function({required String url, required String token, required String title})`.

- [ ] **Step 1:** Update `live_lesson_test.dart`: a LiveKit join answer `{livekit:{url,token}}` calls the opener with that url and token (no `/live-room#` URL); a `livekit:` class with no token opens nothing (assert the opener and the external opener are not called).
- [ ] **Step 2:** Run `flutter test test/student/live_lesson_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Change `joinLiveClass` to pass `url` and `token` to the opener; pass them to the route as a small `LiveRoomArgs` object in `extra`; remove the WebView screen and `Env.webOrigin` use for live.
- [ ] **Step 4:** Run `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5:** Commit `feat(mobile): student joins live classes in the native room`.

### Task 4: Teacher Start class and End class

**Files:**
- Modify: `mobile/lib/data/repositories/teacher_repository.dart` (interface and implementation)
- Modify: `mobile/lib/screens/teacher/teacher_tabs.dart` (today's classes and ClassesTab: Start class for a `livekit:` link)
- Modify: `mobile/test/teacher/` fake repository, plus new `mobile/test/teacher/start_class_test.dart`

**Interfaces:**
- Consumes: `LiveRoomScreen` (host mode, `onEnd`).
- Produces: `Future<({String url, String token})> startLiveClass(int id)` (POST `/teacher/live-classes/{id}/start`, reads `data.livekit`) and `Future<void> endLiveClass(int id)` (POST `/teacher/live-classes/{id}/end`).

- [ ] **Step 1: Write failing tests** in `start_class_test.dart`: `a class with a livekit: link shows Start class instead of Join`, `Start class calls startLiveClass and opens the room as host`, `End class calls endLiveClass; a second tap does not show an error`, `a Meet link class still opens the external link`.
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement the two repository methods, the buttons, and the host room route.
- [ ] **Step 4:** Run `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5:** Commit `feat(mobile): teacher starts and ends LiveKit classes`.

### Task 5: Real-device check and docs

- [ ] **Step 1:** On the Android phone: `flutter run -d RZCY80J92LE --dart-define=API_BASE_URL=http://192.168.1.11:4000/api/v1`. Teacher starts a class, student joins, both tap Share screen. Expected: the other side sees the shared screen; camera and mic work (no `localhost` workaround needed).
- [ ] **Step 2:** Add a short entry to `guidelines/DECISIONS.md` ("Live classes in the app run in a native LiveKit room; screen share is for everyone, Android only") and tick the matching boxes under `phases/`.
- [ ] **Step 3:** Commit `docs: native live room decision`.
